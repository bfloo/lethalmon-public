ya = Yuki::Animation
# Smog — toxic gas cloud filling the screen, using the same sheet as Haze.
#
# This is a full-screen field effect rather than a battler-anchored sprite: the sheet has no
# transparent pixels, so it is centered on screen (set_position 160, 120) with an absolute zoom
# and reduced opacity to keep the battle readable underneath it. Same treatment as Psychic and
# Agility. The sprite is built in animation_user rather than animation_target, since duplicating
# a full-screen effect on both sides would render it twice.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.165], [1, 0.165], [2, 0.165], [3, 0.165], [4, 0.165], [5, 0.165], [6, 0.165], [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 540, 0, 540, 191), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/smog', :animation], [:set_rect, 0, 0, 540, 191], [:zoom=, 1.3], [:set_origin, 270, 95], [:set_position, 160, 120], [:opacity=, 170]),
  ya.resolved(
    ya.se_play('moves/smog'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.6), ya.status_tone(0.9, :target, :poison)))

Battle::MoveAnimation.register_specific_animation(:smog, :first_use, animation_user, animation_target)
