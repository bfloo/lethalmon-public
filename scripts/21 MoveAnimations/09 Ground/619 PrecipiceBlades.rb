ya = Yuki::Animation
# Precipice Blades (Lame Pangéenne) — Groudon's signature: the ground splits open and colossal
# stone blades erupt around every foe at once. Built from Stone Edge's eruption sheet (already the
# canon visual: rock blades bursting from the earth) layered over Earth Power's crack for extra
# mass, both re-tinted molten red-orange, with a heavier shake than Earthquake's for a
# world-splitting feel. Multi-target (adjacent_all_foe): the target track below plays once per foe.
# PB_ prefixed: plain top-level constants are loaded into the shared Object namespace (see
# ScriptLoad#load_scripts), and Earthquake.rb already defines SHAKE_STEP/SHAKE_COUNT/SHAKE_AMPLITUDE.
PB_SHAKE_COUNT = 11
PB_SHAKE_STEP = 0.16
PB_SHAKE_AMPLITUDE = 6
GROUDON_TONE = [1, 0.32, 0.05, 1]

# A short darkening beat before the ground gives way, echoing Dream Eater's use of background_dim
# for a mood shift rather than a plain flash — always closed with an explicit dim=, 0.
animation_user = ya.player(
  ya.background_dim(0.1, 0, 0.3),
  ya.se_play('moves/stone_edge'),
  ya.battle_screen_shake(PB_SHAKE_COUNT, PB_SHAKE_STEP, PB_SHAKE_AMPLITUDE),
  ya.background_dim(0.25, 0.3, 0),
  ya.send_command_to(:background, :dim=, 0)
)

power_frames = [[0, 0.14], [1, 0.14], [2, 0.14], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1]]
power_sprite_frames = power_frames.flat_map { |i, w| [ya.send_command_to(:power, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

edge_frames = [[0, 0.16], [1, 0.16], [2, 0.16], [3, 0.06], [4, 0.06], [5, 0.06], [6, 0.06], [7, 0.06],
               [8, 0.06], [9, 0.06], [10, 0.1]]
edge_sprite_frames = edge_frames.flat_map { |i, w| [ya.send_command_to(:edge, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :power, Sprite, nil, [:load, 'moves/earth_power', :animation],
                   [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:z=, 190], [:set_origin, 52, 132]),
  ya.create_sprite(:viewport, :edge, Sprite, nil, [:load, 'moves/stone_edge', :animation],
                   [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:z=, 200], [:set_origin, 52, 132]),
  ya.resolved(
    ya.tone_animation(0, :power, GROUDON_TONE),
    ya.tone_animation(0, :edge, GROUDON_TONE),
    ya.particle_zoom(0, :power, :target, 1.15, 1.15),
    ya.particle_zoom(0, :edge, :target, 1.4, 1.4),
    ya.particle_on_sprite_command(:power, :target),
    ya.particle_on_sprite_command(:edge, :target),
    ya.wait(0.05),
    # The crack rises first, the blades themselves erupting a beat after.
    ya.parallel(ya.player(*power_sprite_frames), ya.player(ya.wait(0.15), *edge_sprite_frames))
  ),
  ya.dispose_sprite(:power),
  ya.dispose_sprite(:edge)
)

animation_target = ya.parallel(
  animation_target,
  ya.impact_ring(:target, delay: 0.35, count: 14, duration: 0.6, radius: 60, tone: [1, 0.45, 0.1], z: 650),
  ya.player(ya.wait(0.3), ya.sprite_shake(0.5, :target, 6, 6))
)

Battle::MoveAnimation.register_specific_animation(:precipice_blades, :first_use, animation_user, animation_target)
