ya = Yuki::Animation
# Ominous Wind — a ghostly gust, played as a screen-wide field effect.
#
# The sheet is centered on the SCREEN (set_position 160, 120), not on a battler: it's an opaque
# texture with no transparent pixels, so its zoom is absolute rather than anchor-relative, and
# its opacity is lowered to keep the battle readable underneath. Same treatment as Psychic and
# Agility. The animation lives on the user side: the engine duplicates the target-side
# animation per target, and a full-screen effect must never be duplicated.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.165], [1, 0.165], [2, 0.165], [3, 0.165], [4, 0.165], [5, 0.165], [6, 0.165], [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 540, 0, 540, 191), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/ominous_wind', :animation], [:set_rect, 0, 0, 540, 191], [:zoom=, 1.3], [:set_origin, 270, 95], [:set_position, 160, 120], [:opacity=, 170]),
  ya.resolved(
    ya.se_play('moves/ominous_wind'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:ominous_wind, :first_use, animation_user, animation_target)
