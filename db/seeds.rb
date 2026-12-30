# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: 'Star Wars' }, { name: 'Lord of the Rings' }])
#   Character.create(name: 'Luke', movie: movies.first)
admin = User.find_or_create_by(email: 'admin@wod-tracker.com') do |u|
  u.first_name = 'ADMIN'
  u.last_name = 'ADMIN'
  u.sex = :male
  u.weight = 0
  u.role = :admin
  u.password = Rails.application.credentials.admin_password
end

# Movements
abmat_sit_up = Movement.find_or_initialize_by(name: 'AbMat Sit-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, skill_level: :basic)
  movement.save!
end
air_squat = Movement.find_or_initialize_by(name: 'Air Squat').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:squat] }, skill_level: :basic)
  movement.save!
end
back_extensions = Movement.find_or_initialize_by(name: 'Back Extensions').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_extension] }, skill_level: :basic)
  movement.save!
end
back_scale = Movement.find_or_initialize_by(name: 'Back Scale').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:hinge] }, skill_level: :intermediate)
  movement.save!
end
back_squat = Movement.find_or_initialize_by(name: 'Back Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
bar_muscle_up = Movement.find_or_initialize_by(name: 'Bar Muscle-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull], secondary: [:vertical_push] }, equipment: :pull_up_bar,
                             skill_level: :advanced)
  movement.save!
end
barbell_front_rack_lunge = Movement.find_or_initialize_by(name: 'Barbell Front-rack Lunge').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
bench_press = Movement.find_or_initialize_by(name: 'Bench Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:horizontal_push] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
bent_over_row = Movement.find_or_initialize_by(name: 'Bent-over Row').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:horizontal_pull] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
body_blaster = Movement.find_or_initialize_by(name: 'Body Blaster').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push, :vertical_pull] }, skill_level: :intermediate)
  movement.save!
end
box_jump = Movement.find_or_initialize_by(name: 'Box Jump').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, equipment: :box, skill_level: :basic,
                             breakable: false)
  movement.save!
end
box_step_up = Movement.find_or_initialize_by(name: 'Box Step-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:squat] }, equipment: :box,
                             skill_level: :basic, breakable: false)
  movement.save!
end
burpee = Movement.find_or_initialize_by(name: 'Burpee').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] }, skill_level: :basic,
                             breakable: false)
  movement.save!
end
burpee_box_jump = Movement.find_or_initialize_by(name: 'Burpee Box Jump').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] }, equipment: :box,
                             skill_level: :intermediate, breakable: false)
  movement.save!
end
burpee_box_jump_over = Movement.find_or_initialize_by(name: 'Burpee Box Jump-over').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] },
                             equipment: :box, skill_level: :intermediate, breakable: false)
  movement.save!
end
butterfly_pull_up = Movement.find_or_initialize_by(name: 'Butterfly Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :advanced)
  movement.save!
end
chest_to_bar_pull_up = Movement.find_or_initialize_by(name: 'Chest-to-bar Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :intermediate)
  movement.save!
end
chest_to_wall_handstand_push_up = Movement.find_or_initialize_by(name: 'Chest-to-wall Handstand Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:vertical_push] },
                             skill_level: :advanced)
  movement.save!
end
clean = Movement.find_or_initialize_by(name: 'Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
clean_and_jerk = Movement.find_or_initialize_by(name: 'Clean and Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat, :vertical_push],
                                               secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :advanced)
  movement.save!
end
clean_and_push_jerk = Movement.find_or_initialize_by(name: 'Clean and Push Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat, :vertical_push],
                                               secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
squat_clean = Movement.find_or_initialize_by(name: 'Squat Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
deadlift = Movement.find_or_initialize_by(name: 'Deadlift').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
dip = Movement.find_or_initialize_by(name: 'Dip').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_push] }, skill_level: :basic)
  movement.save!
end
double_under = Movement.find_or_initialize_by(name: 'Double-under').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [] }, equipment: :jump_rope,
                             skill_level: :intermediate)
  movement.save!
end
dumbbell_bench_press = Movement.find_or_initialize_by(name: 'Dumbbell Bench Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:horizontal_push] },
                             equipment: :dumbbell, skill_level: :basic)
  movement.save!
end
dumbbell_box_step_up = Movement.find_or_initialize_by(name: 'Dumbbell Box Step-up').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end
dumbbell_clean = Movement.find_or_initialize_by(name: 'Dumbbell Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :dumbbell,
                             skill_level: :intermediate)
  movement.save!
end
dumbbell_deadlift = Movement.find_or_initialize_by(name: 'Dumbbell Deadlift').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge] },
                             equipment: :dumbbell, skill_level: :basic)
  movement.save!
end
dumbbell_farmers_carry = Movement.find_or_initialize_by(name: 'Dumbbell Farmers Carry').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [] },
                             equipment: :dumbbell, skill_level: :basic)
  movement.save!
end
dumbbell_front_squat = Movement.find_or_initialize_by(name: 'Dumbbell Front Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :dumbbell, skill_level: :basic)
  movement.save!
end
dumbbell_front_rack_lunge = Movement.find_or_initialize_by(name: 'Dumbbell Front-rack Lunge').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end
dumbbell_hang_clean = Movement.find_or_initialize_by(name: 'Dumbbell Hang Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end
dumbbell_hang_clean_and_jerk = Movement.find_or_initialize_by(name: 'Dumbbell Hang Clean and Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat, :vertical_push],
                                               secondary: [:vertical_pull] },
                             equipment: :dumbbell,
                             skill_level: :advanced)
  movement.save!
end
dumbbell_hang_power_clean = Movement.find_or_initialize_by(name: 'Dumbbell Hang Power Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :dumbbell,
                             skill_level: :intermediate)
  movement.save!
end
dumbbell_overhead_squat = Movement.find_or_initialize_by(name: 'Dumbbell Overhead Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :dumbbell, skill_level: :advanced)
  movement.save!
end
dumbbell_overhead_walking_lunge = Movement.find_or_initialize_by(name: 'Dumbbell Overhead Walking Lunge').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:squat] },
                             equipment: :dumbbell,
                             skill_level: :advanced)
  movement.save!
end
dumbbell_power_clean = Movement.find_or_initialize_by(name: 'Dumbbell Power Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end
dumbbell_power_snatch = Movement.find_or_initialize_by(name: 'Dumbbell Power Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :advanced)
  movement.save!
end
dumbbell_push_jerk = Movement.find_or_initialize_by(name: 'Dumbbell Push Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end
dumbbell_push_press = Movement.find_or_initialize_by(name: 'Dumbbell Push Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] },
                             equipment: :dumbbell, skill_level: :basic)
  movement.save!
end
dumbbell_squat_snatch = Movement.find_or_initialize_by(name: 'Dumbbell Squat Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat],
                                               secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :advanced)
  movement.save!
end
dumbbell_thruster = Movement.find_or_initialize_by(name: 'Dumbbell Thruster').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:squat], secondary: [:vertical_push] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end
dumbbell_turkish_get_up = Movement.find_or_initialize_by(name: 'Dumbbell Turkish Get-up').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [] },
                             equipment: :dumbbell,
                             skill_level: :advanced)
  movement.save!
end
dumbbell_walking_lunge = Movement.find_or_initialize_by(name: 'Dumbbell Walking Lunge').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :dumbbell, skill_level: :basic)
  movement.save!
end
forward_roll_from_support = Movement.find_or_initialize_by(name: 'Forward Roll From Support').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] },
                             skill_level: :advanced)
  movement.save!
end
freestanding_handstand_push_up = Movement.find_or_initialize_by(name: 'Freestanding Handstand Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:vertical_push] },
                             skill_level: :advanced)
  movement.save!
end
freestanding_shoulder_tap = Movement.find_or_initialize_by(name: 'Freestanding Shoulder Tap').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [] },
                             skill_level: :advanced)
  movement.save!
end
front_scale = Movement.find_or_initialize_by(name: 'Front Scale').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:hinge] }, skill_level: :intermediate)
  movement.save!
end
front_squat = Movement.find_or_initialize_by(name: 'Front Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
ghd_back_extension = Movement.find_or_initialize_by(name: 'GHD Back Extension').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_extension] },
                             skill_level: :intermediate)
  movement.save!
end
ghd_hip_and_back_extension = Movement.find_or_initialize_by(name: 'GHD Hip and Back Extension').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_extension] },
                             skill_level: :intermediate)
  movement.save!
end
ghd_hip_extension = Movement.find_or_initialize_by(name: 'GHD Hip Extension').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_extension] },
                             skill_level: :intermediate)
  movement.save!
end
ghd_sit_up = Movement.find_or_initialize_by(name: 'GHD Sit-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, skill_level: :intermediate)
  movement.save!
end
glide_kip = Movement.find_or_initialize_by(name: 'Glide Kip').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] }, skill_level: :advanced)
  movement.save!
end
good_morning = Movement.find_or_initialize_by(name: 'Good Morning').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
handstand = Movement.find_or_initialize_by(name: 'Handstand').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, skill_level: :intermediate)
  movement.save!
end
handstand_pirouette = Movement.find_or_initialize_by(name: 'Handstand Pirouette').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] },
                             skill_level: :advanced)
  movement.save!
end
handstand_push_up = Movement.find_or_initialize_by(name: 'Handstand Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_push] },
                             skill_level: :advanced)
  movement.save!
end
handstand_walk = Movement.find_or_initialize_by(name: 'Handstand Walk').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] },
                             skill_level: :advanced)
  movement.save!
end
hang_clean = Movement.find_or_initialize_by(name: 'Hang Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
hang_clean_and_push_jerk = Movement.find_or_initialize_by(name: 'Hang Clean and Push Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat, :vertical_push],
                                               secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
hang_power_clean = Movement.find_or_initialize_by(name: 'Hang Power Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
hang_power_snatch = Movement.find_or_initialize_by(name: 'Hang Power Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
hang_snatch = Movement.find_or_initialize_by(name: 'Hang Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :advanced)
  movement.save!
end
hanging_l_sit = Movement.find_or_initialize_by(name: 'Hanging L-sit').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] },
                             equipment: :pull_up_bar, skill_level: :intermediate)
  movement.save!
end
hip_extensions = Movement.find_or_initialize_by(name: 'Hip Extensions').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_extension] },
                             skill_level: :basic)
  movement.save!
end
inverted_burpee = Movement.find_or_initialize_by(name: 'Inverted Burpee').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] },
                             skill_level: :advanced)
  movement.save!
end
jumping_jack = Movement.find_or_initialize_by(name: 'Jumping Jack').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [] }, skill_level: :basic)
  movement.save!
end
jumping_lunge = Movement.find_or_initialize_by(name: 'Jumping Lunge').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:squat] }, skill_level: :basic)
  movement.save!
end
kettlebell_snatch = Movement.find_or_initialize_by(name: 'Kettlebell Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge], secondary: [:vertical_pull] },
                             equipment: :kettlebell, skill_level: :advanced)
  movement.save!
end
kettlebell_sumo_hi_pull = Movement.find_or_initialize_by(name: 'Kettlebell Sumo Hi Pull').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge], secondary: [:vertical_pull] },
                             equipment: :kettlebell,
                             skill_level: :intermediate)
  movement.save!
end
kettlebell_swing = Movement.find_or_initialize_by(name: 'Kettlebell Swing').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge] },
                             equipment: :kettlebell, skill_level: :basic)
  movement.save!
end
l_pull_up = Movement.find_or_initialize_by(name: 'L Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] }, equipment: :pull_up_bar,
                             skill_level: :advanced)
  movement.save!
end
l_sit_hold_on_matador = Movement.find_or_initialize_by(name: 'L Sit Hold on Matador').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] },
                             skill_level: :intermediate)
  movement.save!
end
l_sit = Movement.find_or_initialize_by(name: 'L-sit').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, skill_level: :intermediate)
  movement.save!
end
l_sit_muscle_up = Movement.find_or_initialize_by(name: 'L-sit Muscle-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull], secondary: [:vertical_push, :trunk_flexion] },
                             equipment: :rings, skill_level: :advanced)
  movement.save!
end
l_sit_on_rings = Movement.find_or_initialize_by(name: 'L-sit on Rings').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, equipment: :rings,
                             skill_level: :intermediate)
  movement.save!
end
l_sit_rope_climb = Movement.find_or_initialize_by(name: 'L-sit Rope Climb').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] }, equipment: :rope,
                             skill_level: :advanced, breakable: false)
  movement.save!
end
l_sit_to_shoulder_stand = Movement.find_or_initialize_by(name: 'L-sit to Shoulder Stand').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [] },
                             equipment: :rings,
                             skill_level: :advanced)
  movement.save!
end
lateral_over_barbell_burpee = Movement.find_or_initialize_by(name: 'Lateral Over Barbell Burpee').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:horizontal_push] },
                             equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
legless_rope_climb = Movement.find_or_initialize_by(name: 'Legless Rope Climb').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] },
                             equipment: :rope, skill_level: :advanced, breakable: false)
  movement.save!
end
lunge = Movement.find_or_initialize_by(name: 'Lunge').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:squat] }, skill_level: :basic)
  movement.save!
end
lunge_with_plate_overhead = Movement.find_or_initialize_by(name: 'Lunge with plate overhead').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:squat] },
                             skill_level: :intermediate)
  movement.save!
end
medicine_ball_clean = Movement.find_or_initialize_by(name: 'Medicine-ball Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :medicine_ball, skill_level: :basic)
  movement.save!
end
modified_rope_climb = Movement.find_or_initialize_by(name: 'Modified Rope Climb').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] },
                             equipment: :rope, skill_level: :intermediate, breakable: false)
  movement.save!
end
muscle_snatch = Movement.find_or_initialize_by(name: 'Muscle Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge], secondary: [:vertical_pull, :vertical_push] },
                             equipment: :barbell,
                             skill_level: :advanced)
  movement.save!
end
muscle_up = Movement.find_or_initialize_by(name: 'Muscle-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull], secondary: [:vertical_push] }, skill_level: :advanced)
  movement.save!
end
over_the_bar_burpee = Movement.find_or_initialize_by(name: 'Over the bar Burpee').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
over_the_medball_burpee = Movement.find_or_initialize_by(name: 'Over the medball Burpee').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] },
                             equipment: :medicine_ball,
                             skill_level: :intermediate)
  movement.save!
end
overhead_dumbbell_lunge = Movement.find_or_initialize_by(name: 'Overhead Dumbbell Lunge').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :dumbbell,
                             skill_level: :intermediate)
  movement.save!
end
overhead_squat = Movement.find_or_initialize_by(name: 'Overhead Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
power_clean = Movement.find_or_initialize_by(name: 'Power Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
power_clean_and_split_jerk = Movement.find_or_initialize_by(name: 'Power Clean and Split Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat, :vertical_push], secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :advanced)
  movement.save!
end
power_snatch = Movement.find_or_initialize_by(name: 'Power Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :advanced)
  movement.save!
end
pull_over = Movement.find_or_initialize_by(name: 'Pull-over').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] }, equipment: :pull_up_bar,
                             skill_level: :advanced)
  movement.save!
end
pull_up = Movement.find_or_initialize_by(name: 'Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] }, equipment: :pull_up_bar,
                             skill_level: :intermediate)
  movement.save!
end
push_jerk = Movement.find_or_initialize_by(name: 'Push Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] }, equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
push_press = Movement.find_or_initialize_by(name: 'Push Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
push_up = Movement.find_or_initialize_by(name: 'Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] }, skill_level: :basic)
  movement.save!
end
deficit_push_up = Movement.find_or_initialize_by(name: 'Deficit Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] },
                             skill_level: :intermediate)
  movement.save!
end
renegade_row = Movement.find_or_initialize_by(name: 'Renegade Row').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:horizontal_pull] }, equipment: :dumbbell,
                             skill_level: :intermediate)
  movement.save!
end
rest = Movement.find_or_initialize_by(name: 'Rest').tap do |movement|
  movement.assign_attributes(family: :rest, function_roles: { primary: [] }, skill_level: :basic)
  movement.save!
end
ring_dip = Movement.find_or_initialize_by(name: 'Ring Dip').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_push] }, equipment: :rings,
                             skill_level: :intermediate)
  movement.save!
end
ring_muscle_up = Movement.find_or_initialize_by(name: 'Ring Muscle-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull], secondary: [:vertical_push] }, equipment: :rings,
                             skill_level: :advanced)
  movement.save!
end
ring_push_up = Movement.find_or_initialize_by(name: 'Ring Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] }, equipment: :rings,
                             skill_level: :intermediate)
  movement.save!
end
ring_row = Movement.find_or_initialize_by(name: 'Ring Row').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_pull] }, equipment: :rings,
                             skill_level: :basic)
  movement.save!
end
rope_climb = Movement.find_or_initialize_by(name: 'Rope Climb').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] }, equipment: :rope,
                             skill_level: :intermediate, breakable: false)
  movement.save!
end
row = Movement.find_or_initialize_by(name: 'Row').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [:horizontal_pull] }, equipment: :machine,
                             skill_level: :basic, breakable: false)
  movement.save!
end
run = Movement.find_or_initialize_by(name: 'Run').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [] }, skill_level: :basic)
  movement.save!
end
shoot_through = Movement.find_or_initialize_by(name: 'Shoot-through').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, skill_level: :intermediate)
  movement.save!
end
shoulder_press = Movement.find_or_initialize_by(name: 'Shoulder Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
shoulder_to_overhead = Movement.find_or_initialize_by(name: 'Shoulder to Overhead').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
single_leg_squat_pistol = Movement.find_or_initialize_by(name: 'Single-leg Squat (Pistol)').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:squat] },
                             skill_level: :advanced)
  movement.save!
end
single_under = Movement.find_or_initialize_by(name: 'Single-under').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [] }, equipment: :jump_rope,
                             skill_level: :basic)
  movement.save!
end
sit_up = Movement.find_or_initialize_by(name: 'Sit-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, skill_level: :basic)
  movement.save!
end
skin_the_cat = Movement.find_or_initialize_by(name: 'Skin the Cat').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, equipment: :rings,
                             skill_level: :advanced)
  movement.save!
end
slam_ball = Movement.find_or_initialize_by(name: 'Slam Ball').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge] }, equipment: :medicine_ball,
                             skill_level: :basic)
  movement.save!
end
sled_drag = Movement.find_or_initialize_by(name: 'Sled Drag').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [] }, equipment: :sled,
                             skill_level: :basic, breakable: false)
  movement.save!
end
sled_pull = Movement.find_or_initialize_by(name: 'Sled Pull').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:horizontal_pull] }, equipment: :sled,
                             skill_level: :basic, breakable: false)
  movement.save!
end
snatch = Movement.find_or_initialize_by(name: 'Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat],
                                               secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
snatch_balance = Movement.find_or_initialize_by(name: 'Snatch Balance').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
sots_press = Movement.find_or_initialize_by(name: 'Sots Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] }, equipment: :barbell,
                             skill_level: :advanced)
  movement.save!
end
split_clean = Movement.find_or_initialize_by(name: 'Split Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :advanced)
  movement.save!
end
split_jerk = Movement.find_or_initialize_by(name: 'Split Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] }, equipment: :barbell,
                             skill_level: :advanced)
  movement.save!
end
split_snatch = Movement.find_or_initialize_by(name: 'Split Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :advanced)
  movement.save!
end
straddle_press_to_handstand = Movement.find_or_initialize_by(name: 'Straddle Press to Handstand').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [] },
                             skill_level: :advanced)
  movement.save!
end
strict_bar_muscle_up = Movement.find_or_initialize_by(name: 'Strict Bar Muscle-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull], secondary: [:vertical_push] },
                             equipment: :pull_up_bar, skill_level: :advanced)
  movement.save!
end
strict_chest_to_bar_pull_up = Movement.find_or_initialize_by(name: 'Strict Chest-to-bar Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:vertical_pull] },
                             equipment: :pull_up_bar,
                             skill_level: :advanced)
  movement.save!
end
strict_handstand_push_up = Movement.find_or_initialize_by(name: 'Strict Handstand Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:vertical_push] },
                             skill_level: :advanced)
  movement.save!
end
strict_knees_to_elbows = Movement.find_or_initialize_by(name: 'Strict Knees-to-elbows').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] },
                             equipment: :pull_up_bar,
                             skill_level: :intermediate)
  movement.save!
end
strict_muscle_up = Movement.find_or_initialize_by(name: 'Strict Muscle-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull], secondary: [:vertical_push] },
                             skill_level: :advanced)
  movement.save!
end
strict_pull_up = Movement.find_or_initialize_by(name: 'Strict Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :intermediate)
  movement.save!
end
strict_toes_to_bar = Movement.find_or_initialize_by(name: 'Strict Toes-to-bar').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] },
                             equipment: :pull_up_bar, skill_level: :intermediate)
  movement.save!
end
strict_toes_to_rings = Movement.find_or_initialize_by(name: 'Strict Toes-to-rings').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] },
                             equipment: :rings, skill_level: :intermediate)
  movement.save!
end
sumo_deadlift = Movement.find_or_initialize_by(name: 'Sumo Deadlift').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge] },
                             equipment: :barbell, skill_level: :basic)
  movement.save!
end
sumo_deadlift_high_pull = Movement.find_or_initialize_by(name: 'Sumo Deadlift High Pull').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge], secondary: [:vertical_pull] },
                             equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
swim = Movement.find_or_initialize_by(name: 'Swim').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [] }, skill_level: :basic)
  movement.save!
end
swing_to_backward_roll_to_support = Movement.find_or_initialize_by(name: 'Swing to Backward Roll to Support').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:trunk_flexion] },
                             equipment: :rings,
                             skill_level: :advanced)
  movement.save!
end
tempo_jerk = Movement.find_or_initialize_by(name: 'Tempo Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] }, equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
thruster = Movement.find_or_initialize_by(name: 'Thruster').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:squat], secondary: [:vertical_push] },
                             equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
toes_to_bar = Movement.find_or_initialize_by(name: 'Toes to Bar').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, equipment: :pull_up_bar,
                             skill_level: :intermediate)
  movement.save!
end
toes_to_bar_pull_up = Movement.find_or_initialize_by(name: 'Toes to Bar + Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion, :vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :advanced)
  movement.save!
end
tuck_up = Movement.find_or_initialize_by(name: 'Tuck-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, skill_level: :basic)
  movement.save!
end
v_up = Movement.find_or_initialize_by(name: 'V-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, skill_level: :basic)
  movement.save!
end
walking_lunge = Movement.find_or_initialize_by(name: 'Walking Lunge').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:squat] }, skill_level: :basic)
  movement.save!
end
wall_walk = Movement.find_or_initialize_by(name: 'Wall Walk').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, skill_level: :intermediate)
  movement.save!
end
wall_ball_shot = Movement.find_or_initialize_by(name: 'Wall-ball Shot').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:squat], secondary: [:vertical_push] },
                             equipment: :medicine_ball, skill_level: :basic)
  movement.save!
end
windshield_wiper = Movement.find_or_initialize_by(name: 'Windshield Wiper').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] },
                             skill_level: :advanced)
  movement.save!
end
zercher_squat = Movement.find_or_initialize_by(name: 'Zercher Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end

# Movements first introduced by the Open workouts
bar_facing_burpee = Movement.find_or_initialize_by(name: 'Bar-facing Burpee').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
box_jump_over = Movement.find_or_initialize_by(name: 'Box Jump-over').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, equipment: :box,
                             skill_level: :basic, breakable: false)
  movement.save!
end
shuttle_box_jump_over = Movement.find_or_initialize_by(name: 'Shuttle Box Jump-over').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, equipment: :box,
                             skill_level: :basic, breakable: false)
  movement.save!
end
ground_to_overhead = Movement.find_or_initialize_by(name: 'Ground to Overhead').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat, :vertical_push],
                                               secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
medicine_ball_box_step_over = Movement.find_or_initialize_by(name: 'Medicine-ball Box Step-over').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :medicine_ball, skill_level: :intermediate)
  movement.save!
end
lateral_burpee_over_dumbbell = Movement.find_or_initialize_by(name: 'Lateral Burpee Over Dumbbell').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end

# Movements first introduced by the Hero workouts
bear_crawl = Movement.find_or_initialize_by(name: 'Bear Crawl').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, skill_level: :basic)
  movement.save!
end
bike = Movement.find_or_initialize_by(name: 'Air Bike').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [] }, equipment: :machine,
                             skill_level: :basic, breakable: false)
  movement.save!
end
broad_jump = Movement.find_or_initialize_by(name: 'Broad Jump').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, skill_level: :basic)
  movement.save!
end
barbell_back_rack_step_up = Movement.find_or_initialize_by(name: 'Barbell Back-rack Step-up').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
barbell_step_up = Movement.find_or_initialize_by(name: 'Barbell Step-up').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
bar_hang = Movement.find_or_initialize_by(name: 'Bar Hang').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, equipment: :pull_up_bar,
                             skill_level: :basic)
  movement.save!
end
burpee_bar_muscle_up = Movement.find_or_initialize_by(name: 'Burpee Bar Muscle-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:horizontal_push, :vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :advanced)
  movement.save!
end
burpee_chest_to_bar_pull_up = Movement.find_or_initialize_by(name: 'Burpee Chest-to-bar Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:horizontal_push, :vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :advanced)
  movement.save!
end
burpee_muscle_up = Movement.find_or_initialize_by(name: 'Burpee Muscle-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:horizontal_push, :vertical_pull] },
                             skill_level: :advanced)
  movement.save!
end
burpee_pull_up = Movement.find_or_initialize_by(name: 'Burpee Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:horizontal_push, :vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :intermediate)
  movement.save!
end
burpee_to_target = Movement.find_or_initialize_by(name: 'Burpee to Target').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] },
                             skill_level: :basic)
  movement.save!
end
box_step_over = Movement.find_or_initialize_by(name: 'Box Step-over').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:squat] }, equipment: :box,
                             skill_level: :basic, breakable: false)
  movement.save!
end
deficit_handstand_push_up = Movement.find_or_initialize_by(name: 'Deficit Handstand Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_push] },
                             skill_level: :advanced)
  movement.save!
end
deficit_strict_handstand_push_up = Movement.find_or_initialize_by(name: 'Deficit Strict Handstand Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_push] },
                             skill_level: :advanced)
  movement.save!
end
dumbbell_burpee_deadlift = Movement.find_or_initialize_by(name: 'Dumbbell Burpee Deadlift').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :horizontal_push] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end
dumbbell_hang_split_snatch = Movement.find_or_initialize_by(name: 'Dumbbell Hang Split Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat],
                                               secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :advanced)
  movement.save!
end
dumbbell_hang_squat_clean = Movement.find_or_initialize_by(name: 'Dumbbell Hang Squat Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end
dumbbell_split_clean = Movement.find_or_initialize_by(name: 'Dumbbell Split Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :advanced)
  movement.save!
end
dumbbell_squat_clean = Movement.find_or_initialize_by(name: 'Dumbbell Squat Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end
dumbbell_squat_clean_thruster = Movement.find_or_initialize_by(name: 'Dumbbell Squat Clean Thruster').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat, :vertical_push],
                                               secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :advanced)
  movement.save!
end
dumbbell_waiters_walk = Movement.find_or_initialize_by(name: 'Dumbbell Waiters Walk').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [] }, equipment: :dumbbell,
                             skill_level: :intermediate)
  movement.save!
end
farmers_carry = Movement.find_or_initialize_by(name: 'Farmers Carry').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [] }, skill_level: :basic)
  movement.save!
end
forward_roll = Movement.find_or_initialize_by(name: 'Forward Roll').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, skill_level: :basic)
  movement.save!
end
hand_release_push_up = Movement.find_or_initialize_by(name: 'Hand-release Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] }, skill_level: :basic)
  movement.save!
end
hang_squat_clean = Movement.find_or_initialize_by(name: 'Hang Squat Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
hanging_hip_touch = Movement.find_or_initialize_by(name: 'Hanging Hip Touch').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] },
                             equipment: :pull_up_bar, skill_level: :intermediate)
  movement.save!
end
inverted_ring_lower = Movement.find_or_initialize_by(name: 'Inverted Ring Lower').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, equipment: :rings,
                             skill_level: :advanced)
  movement.save!
end
jerk = Movement.find_or_initialize_by(name: 'Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
kettlebell_clean_and_jerk = Movement.find_or_initialize_by(name: 'Kettlebell Clean and Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat, :vertical_push],
                                               secondary: [:vertical_pull] },
                             equipment: :kettlebell, skill_level: :advanced)
  movement.save!
end
kettlebell_goblet_squat = Movement.find_or_initialize_by(name: 'Kettlebell Goblet Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :kettlebell, skill_level: :basic)
  movement.save!
end
kettlebell_thruster = Movement.find_or_initialize_by(name: 'Kettlebell Thruster').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:squat], secondary: [:vertical_push] },
                             equipment: :kettlebell, skill_level: :intermediate)
  movement.save!
end
knees_to_elbows = Movement.find_or_initialize_by(name: 'Knees-to-elbows').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] },
                             equipment: :pull_up_bar, skill_level: :intermediate)
  movement.save!
end
overhead_walk = Movement.find_or_initialize_by(name: 'Overhead Walk').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [] }, skill_level: :intermediate)
  movement.save!
end
overhead_walking_lunge = Movement.find_or_initialize_by(name: 'Overhead Walking Lunge').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             skill_level: :intermediate)
  movement.save!
end
parallette_handstand_push_up = Movement.find_or_initialize_by(name: 'Parallette Handstand Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_push] },
                             skill_level: :advanced)
  movement.save!
end
plate_carry = Movement.find_or_initialize_by(name: 'Plate Carry').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [] }, equipment: :plate, skill_level: :basic)
  movement.save!
end
ring_handstand_push_up = Movement.find_or_initialize_by(name: 'Ring Handstand Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_push] }, equipment: :rings,
                             skill_level: :advanced)
  movement.save!
end
sandbag_carry = Movement.find_or_initialize_by(name: 'Sandbag Carry').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [] }, equipment: :sandbag, skill_level: :intermediate)
  movement.save!
end
sandbag_clean = Movement.find_or_initialize_by(name: 'Sandbag Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat], secondary: [:vertical_pull] },
                             equipment: :sandbag, skill_level: :intermediate)
  movement.save!
end
shuttle_run = Movement.find_or_initialize_by(name: 'Shuttle Run').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [] }, skill_level: :basic)
  movement.save!
end
sled_push = Movement.find_or_initialize_by(name: 'Sled Push').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:horizontal_push] }, equipment: :sled,
                             skill_level: :basic, breakable: false)
  movement.save!
end
squat_clean_thruster = Movement.find_or_initialize_by(name: 'Squat Clean Thruster').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat, :vertical_push],
                                               secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
squat_snatch = Movement.find_or_initialize_by(name: 'Squat Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat],
                                               secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
stiff_legged_deadlift = Movement.find_or_initialize_by(name: 'Stiff-legged Deadlift').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
strict_burpee_pull_up = Movement.find_or_initialize_by(name: 'Strict Burpee Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics,
                             function_roles: { primary: [:horizontal_push, :vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :intermediate)
  movement.save!
end
toes_to_rings = Movement.find_or_initialize_by(name: 'Toes-to-rings').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, equipment: :rings,
                             skill_level: :intermediate)
  movement.save!
end
triple_under = Movement.find_or_initialize_by(name: 'Triple-under').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [] }, equipment: :jump_rope,
                             skill_level: :advanced)
  movement.save!
end
turkish_get_up = Movement.find_or_initialize_by(name: 'Turkish Get-up').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [] }, skill_level: :advanced)
  movement.save!
end
wall_ball_two_for_one = Movement.find_or_initialize_by(name: 'Wall-ball Two-for-one').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:squat], secondary: [:vertical_push] },
                             equipment: :medicine_ball, skill_level: :intermediate)
  movement.save!
end
weighted_pull_up = Movement.find_or_initialize_by(name: 'Weighted Pull-up').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :advanced)
  movement.save!
end

# Movements first introduced by the partner/team Hero workouts
barbell_carry = Movement.find_or_initialize_by(name: 'Barbell Carry').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
buddy_carry = Movement.find_or_initialize_by(name: 'Buddy Carry').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, skill_level: :intermediate)
  movement.save!
end
burpee_over_rower = Movement.find_or_initialize_by(name: 'Burpee Over Rower').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] },
                             equipment: :machine, skill_level: :intermediate, breakable: false)
  movement.save!
end
dumbbell_bent_over_row = Movement.find_or_initialize_by(name: 'Dumbbell Bent-over Row').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:horizontal_pull] },
                             equipment: :dumbbell, skill_level: :basic)
  movement.save!
end
dumbbell_floor_press = Movement.find_or_initialize_by(name: 'Dumbbell Floor Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:horizontal_push] },
                             equipment: :dumbbell, skill_level: :basic)
  movement.save!
end
dumbbell_lunge = Movement.find_or_initialize_by(name: 'Dumbbell Lunge').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :dumbbell,
                             skill_level: :basic)
  movement.save!
end
flutter_kick = Movement.find_or_initialize_by(name: 'Flutter Kick').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] }, skill_level: :basic)
  movement.save!
end
handstand_hold = Movement.find_or_initialize_by(name: 'Handstand Hold').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [] }, skill_level: :intermediate)
  movement.save!
end

three_position_power_snatch = Movement.find_or_initialize_by(name: '3-Position Power Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat],
                                               secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
bike_erg = Movement.find_or_initialize_by(name: 'Bike Erg').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [] }, equipment: :machine,
                             skill_level: :basic, breakable: false)
  movement.save!
end
box_squat = Movement.find_or_initialize_by(name: 'Box Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :barbell,
                             skill_level: :basic)
  movement.save!
end
bulgarian_split_squat = Movement.find_or_initialize_by(name: 'Bulgarian Split Squat').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:squat] }, skill_level: :intermediate)
  movement.save!
end
clean_pull = Movement.find_or_initialize_by(name: 'Clean Pull').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge], secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
devil_press = Movement.find_or_initialize_by(name: 'Devil Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :horizontal_push], secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :advanced)
  movement.save!
end
dumbbell_goblet_squat = Movement.find_or_initialize_by(name: 'Dumbbell Goblet Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :dumbbell,
                             skill_level: :basic)
  movement.save!
end
dumbbell_shoulder_press = Movement.find_or_initialize_by(name: 'Dumbbell Shoulder Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] },
                             equipment: :dumbbell, skill_level: :basic)
  movement.save!
end
dumbbell_shoulder_to_overhead = Movement.find_or_initialize_by(name: 'Dumbbell Shoulder to Overhead').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] },
                             equipment: :dumbbell, skill_level: :intermediate)
  movement.save!
end
dumbbell_snatch = Movement.find_or_initialize_by(name: 'Dumbbell Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat],
                                               secondary: [:vertical_pull] },
                             equipment: :dumbbell, skill_level: :advanced)
  movement.save!
end
front_box_squat = Movement.find_or_initialize_by(name: 'Front Box Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
front_pause_squat = Movement.find_or_initialize_by(name: 'Front Pause Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
front_rack_lunges = Movement.find_or_initialize_by(name: 'Front Rack Lunges').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] }, equipment: :barbell,
                             skill_level: :intermediate)
  movement.save!
end
glute_bridge = Movement.find_or_initialize_by(name: 'Glute Bridge').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:hinge] }, skill_level: :basic)
  movement.save!
end
hang_squat_snatch = Movement.find_or_initialize_by(name: 'Hang Squat Snatch').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat],
                                               secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
muscle_clean = Movement.find_or_initialize_by(name: 'Muscle Clean').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge], secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
power_clean_and_jerk = Movement.find_or_initialize_by(name: 'Power Clean and Jerk').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge, :squat, :vertical_push],
                                               secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :advanced)
  movement.save!
end
reverse_burpee = Movement.find_or_initialize_by(name: 'Reverse Burpee').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] },
                             skill_level: :basic)
  movement.save!
end
seated_press = Movement.find_or_initialize_by(name: 'Seated Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] },
                             equipment: :barbell, skill_level: :basic)
  movement.save!
end
single_leg_deadlift = Movement.find_or_initialize_by(name: 'Single-leg Deadlift').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge] },
                             skill_level: :intermediate)
  movement.save!
end
ski_erg = Movement.find_or_initialize_by(name: 'Ski Erg').tap do |movement|
  movement.assign_attributes(family: :monostructural, function_roles: { primary: [] }, equipment: :machine,
                             skill_level: :basic, breakable: false)
  movement.save!
end
snatch_grip_push_press = Movement.find_or_initialize_by(name: 'Snatch Grip Push Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end
snatch_pull = Movement.find_or_initialize_by(name: 'Snatch Pull').tap do |movement|
  movement.assign_attributes(family: :weightlifting,
                             function_roles: { primary: [:hinge], secondary: [:vertical_pull] },
                             equipment: :barbell, skill_level: :intermediate)
  movement.save!
end

# Common scaling variants (substitution targets in db/seeds/movement_substitutions.rb)
banded_pull_up = Movement.find_or_initialize_by(name: 'Banded Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :basic)
  movement.save!
end
banded_strict_pull_up = Movement.find_or_initialize_by(name: 'Banded Strict Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :basic)
  movement.save!
end
box_pistol = Movement.find_or_initialize_by(name: 'Box Pistol').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:squat] }, equipment: :box,
                             skill_level: :intermediate)
  movement.save!
end
hand_elevated_push_up = Movement.find_or_initialize_by(name: 'Hand-elevated Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] }, skill_level: :basic)
  movement.save!
end
hanging_knee_raise = Movement.find_or_initialize_by(name: 'Hanging Knee Raise').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:trunk_flexion] },
                             equipment: :pull_up_bar, skill_level: :basic)
  movement.save!
end
jumping_chest_to_bar_pull_up = Movement.find_or_initialize_by(name: 'Jumping Chest-to-bar Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :basic)
  movement.save!
end
jumping_muscle_up = Movement.find_or_initialize_by(name: 'Jumping Muscle-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull], secondary: [:vertical_push] },
                             equipment: :rings, skill_level: :intermediate)
  movement.save!
end
jumping_pull_up = Movement.find_or_initialize_by(name: 'Jumping Pull-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] },
                             equipment: :pull_up_bar, skill_level: :basic)
  movement.save!
end
kettlebell_deadlift = Movement.find_or_initialize_by(name: 'Kettlebell Deadlift').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge] },
                             equipment: :kettlebell, skill_level: :basic)
  movement.save!
end
knee_push_up = Movement.find_or_initialize_by(name: 'Knee Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] }, skill_level: :basic)
  movement.save!
end
medicine_ball_front_squat = Movement.find_or_initialize_by(name: 'Medicine-ball Front Squat').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:squat] },
                             equipment: :medicine_ball, skill_level: :basic)
  movement.save!
end
medicine_ball_push_press = Movement.find_or_initialize_by(name: 'Medicine-ball Push Press').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:vertical_push] },
                             equipment: :medicine_ball, skill_level: :basic)
  movement.save!
end
pike_push_up = Movement.find_or_initialize_by(name: 'Pike Push-up').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_push] }, skill_level: :intermediate)
  movement.save!
end
pull_to_stand = Movement.find_or_initialize_by(name: 'Pull-to-stand').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:vertical_pull] },
                             equipment: :rope, skill_level: :basic)
  movement.save!
end
russian_kettlebell_swing = Movement.find_or_initialize_by(name: 'Russian Kettlebell Swing').tap do |movement|
  movement.assign_attributes(family: :weightlifting, function_roles: { primary: [:hinge] },
                             equipment: :kettlebell, skill_level: :basic)
  movement.save!
end
up_down = Movement.find_or_initialize_by(name: 'Up-down').tap do |movement|
  movement.assign_attributes(family: :gymnastics, function_roles: { primary: [:horizontal_push] }, skill_level: :basic,
                             breakable: false)
  movement.save!
end

# Programs
CF_PROGRAM = Program.find_or_create_by(name: 'Crossfit.com')
CF_PROGRAM.subscriptions.find_or_create_by(user: admin) do |subscription|
  subscription.role = :owner
end

# Anchors a seeded schedule's posted_at to 6pm America/Los_Angeles, matching
# ScrapeCfWodJob#posted_at_for. The app's Time.zone (UTC) casts a bare Date to midnight UTC,
# which falls on the *previous* calendar day once localized for a US-timezone viewer (see
# programs/show.html.slim's local_time rendering) -- shared here so seed files stay consistent
# with the schedules the live scraper creates.
posted_at_on = lambda do |date|
  ActiveSupport::TimeZone['America/Los_Angeles'].local(date.year, date.month, date.day, 18)
end

%w[
  benchmark_workouts
  hero_workouts
  open_workouts
  cf_workouts
  movement_substitutions
  workout_stimulus
].each do |seed_file|
  seed_path = Rails.root.join('db/seeds', "#{seed_file}.rb")
  # Evaluate local seed files in this binding so movement locals are shared.
  # rubocop:disable-next Security/Eval
  eval(seed_path.read, binding, seed_path.to_s)
end
