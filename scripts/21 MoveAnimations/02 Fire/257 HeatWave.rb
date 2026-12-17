ya = Yuki::Animation
# Heat Wave — a field-wide heat haze washes over the screen (8 frames of 540x191).
#
# Full-screen effect: the sheet is centered on the SCREEN (set_position 160, 120) rather than on
# a battler, since it's an opaque texture with no transparent pixels. Zoom is therefore absolute
# (there is no anchor to scale against) and opacity is lowered to keep the battle readable
# underneath.
#
# The animation lives on the user side: the engine duplicates the target-side animation once per
# target in double battles, and a full-screen effect must never run more than once.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1],
               [0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 540, 0, 540, 191), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/heat_wave', :animation], [:set_rect, 0, 0, 540, 191], [:zoom=, 1.3], [:set_origin, 270, 95], [:set_position, 160, 120], [:opacity=, 170]),
  ya.resolved(
    ya.se_play('moves/heat_wave'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Burn status tint: the haze covers the screen from the first pass of the sheet (animation runs
# 1.70s, sound 2.28s).
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.6), ya.status_tone(0.9, :target, :burn)))

Battle::MoveAnimation.register_specific_animation(:heat_wave, :first_use, animation_user, animation_target)
