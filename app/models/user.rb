class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable

  has_many :passkeys, dependent: :destroy

  enum :role, { admin: 0, user: 1 }
  attribute :sex, :integer
  enum :sex, { female: 0, male: 1 }
  # Display preference for loads, which are stored canonically in pounds: imperial shows lb, metric
  # shows kg. Does not affect stored magnitude or workout identity.
  enum :unit_system, { imperial: 0, metric: 1 }, prefix: :unit_system

  # WebAuthn user handle: a stable, random id (never the email or database id) that authenticators
  # store alongside each passkey. Generated the first time a user adds a passkey.
  def ensure_webauthn_id!
    update!(webauthn_id: WebAuthn.generate_user_id) if webauthn_id.blank?
    webauthn_id
  end

  def load_display_unit
    unit_system_metric? ? :kg : :lb
  end

  has_many :logs, dependent: :destroy
  has_many :athlete_capabilities, dependent: :destroy
  has_many :movement_logs, through: :logs
  has_many :workouts, -> { distinct }, through: :logs
  # Unordered: DISTINCT can't sort by the movement_logs.id order inherited from Log#movement_logs.
  has_many :movements, -> { distinct.unscope(:order) }, through: :movement_logs
  has_many :subscriptions, dependent: :destroy
  has_many :sugarwod_imports, dependent: :destroy
  has_many :programs, through: :subscriptions do
    def manageable
      where(subscriptions: { role: [:owner, :coach] })
    end
  end
  has_many :schedules, through: :programs
  has_many :scheduled_workouts, through: :schedules, source: :workout, class_name: 'Workout'

  validates :email, :first_name, :last_name, :weight, :sex, presence: true

  def name
    "#{first_name} #{last_name}"
  end

  def logged_workout?(workout)
    workouts.find_by(id: workout.id).present?
  end

  # Heaviest load logged for a single rep of the movement: the PRs page's 1-rep record (a log with
  # distance, duration or calories alongside is a different test).
  def one_rep_max(movement)
    movement_logs.where(movement:, reps: 1, distance: nil, duration_seconds: nil, calories: nil).maximum(:load)
  end

  def personal_records
    candidates = movement_logs
                 .where('reps IS NOT NULL OR load IS NOT NULL OR distance IS NOT NULL ' \
                        'OR calories IS NOT NULL OR duration_seconds IS NOT NULL')
                 .reorder(nil)
    MovementRecordSet.new(candidates).records
  end

  def workout_records
    logs
      .group_by(&:workout_id)
      .values
      .select { |workout_logs| repeated_metcon?(workout_logs) }
      .map { |workout_logs| best_log(workout_logs) }
  end

  private

  # Lift workouts are already represented on the movement PR page (grouped by rep count), and a
  # workout logged only once has nothing to be a "record" against.
  def repeated_metcon?(workout_logs)
    workout_logs.size > 1 && !workout_logs.first.workout.score_weight?
  end

  def best_log(workout_logs)
    workout_logs.max_by(&:rank_value)
  end
end
