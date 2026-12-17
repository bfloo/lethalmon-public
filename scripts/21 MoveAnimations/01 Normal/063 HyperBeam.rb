ya = Yuki::Animation
# Hyper Beam — sustained beam with a white-hot core, ringed yellow to red, its gradient scrolling
# toward the target.
#
# A stream of individual segments never reads as a beam: each one keeps its own speed and edge, so
# the eye sees motion where a laser should look immobile and continuous. The beam is instead a
# single sprite stretched between the two battlers every frame (see 00 Helpers/009 Beam.rb).
#
# The audio is a sustained blast rather than a strike, loud from 0.10s to roughly 2.05s: there is no
# user lunge and no long wind-up here, and the beam must be fully established by 0.35s at the
# latest, otherwise the sound starts before anything visible has fired.
charge_end = 0.18
beam_start = 0.18
beam_grow = 0.12
beam_end = 1.90
beam_fade = 0.18
particle_z = 600
mouth_y = -34          # height on the user's body the beam departs from
hit_y = -30            # height on the target the beam strikes
hold = beam_end - beam_start - beam_grow

# 1: charge orb in front of the user
create_orb = ya.create_sprite(:viewport, 'hb_orb', Sprite, nil,
                              [:load, 'moves/hyper_beam_orb', :animation],
                              [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 16, 16])
orb_animation = ya.player(
  ya.particle_on_sprite_command('hb_orb', :user, 0, mouth_y),
  ya.particle_zoom(charge_end, 'hb_orb', :user, 0, 1.5, distortion: :SQUARE010_DISTORTION),
  # Stays on as the beam's mouth for the whole shot, pulsing, rather than disappearing.
  ya.particle_zoom(beam_end - charge_end, 'hb_orb', :user, 1.5, 1.15, distortion: :SQUARE010_DISTORTION),
  ya.parallel(
    ya.particle_zoom(0.35, 'hb_orb', :user, 1.15, 0),
    ya.opacity_change(0.35, 'hb_orb', 255, 0)
  ),
  ya.dispose_sprite('hb_orb')
)

# 2: the beam itself, a single sprite stretched from user to target.
# Origin is the sprite's left edge at mid-height (0, 28 for a 56px-tall window): that point is
# anchored on the user, and zoom_x extends the beam toward the target. A centered origin would
# grow it from the middle in both directions instead.
# The sheet is 256px wide but only 128 are displayed; the unused half feeds the scrolling pattern.
ray_unit = 128         # displayed window width, half the sheet
ray_scroll = 260       # pattern scroll speed along the beam, in px/s
create_ray = ya.create_sprite(:viewport, 'hb_ray', Sprite, nil,
                              [:load, 'moves/hyper_beam_ray', :animation],
                              [:set_rect, 0, 0, ray_unit, 56], [:zoom_x=, 0], [:opacity=, 0],
                              [:z=, particle_z], [:set_origin, 0, 28])

# scroll_from chains the three phases: each resumes the pattern where the previous one left off.
# Without it, time_factor restarting at 0 on each phase would make the gradient jump backward
# twice — once after the beam establishes, once when it starts fading.
ray_animation = ya.player(
  ya.wait(beam_start),
  ya.send_command_to('hb_ray', :opacity=, 255),
  # Establish: the beam shoots out from the user and reaches the target.
  ya.beam(beam_grow, 'hb_ray', :user, :target, mouth_y, hit_y,
          unit_width: ray_unit, scroll: ray_scroll),
  # Hold. grow: false keeps the beam fully stretched while still recomputing the gap every frame,
  # so it tracks the target through knockback and shake instead of detaching from it. Thickness
  # pulses in parallel via zoom_y, which the helper leaves alone.
  ya.parallel(
    ya.beam(hold, 'hb_ray', :user, :target, mouth_y, hit_y, grow: false,
            unit_width: ray_unit, scroll: ray_scroll, scroll_from: ray_scroll * beam_grow),
    ya.player(
      *4.times.flat_map do
        [ya.scalar(hold / 8, 'hb_ray', :zoom_y=, 1.0, 0.82),
         ya.scalar(hold / 8, 'hb_ray', :zoom_y=, 0.82, 1.0)]
      end
    )
  ),
  # Fade: the beam stays stretched and fades out rather than retracting.
  ya.parallel(
    ya.beam(beam_fade, 'hb_ray', :user, :target, mouth_y, hit_y, grow: false,
            unit_width: ray_unit, scroll: ray_scroll,
            scroll_from: ray_scroll * (beam_grow + hold)),
    ya.opacity_change(beam_fade, 'hb_ray', 255, 0)
  ),
  ya.dispose_sprite('hb_ray')
)

# 3: impact point on the target, pulsing for as long as the beam holds.
create_hit = ya.create_sprite(:viewport, 'hb_hit', Sprite, nil,
                              [:load, 'moves/hyper_beam_orb', :animation],
                              [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 16, 16])
hit_animation = ya.player(
  # The beam reaches the target as soon as it's established, at 0.30s.
  ya.wait(beam_start + beam_grow),
  ya.particle_on_sprite_command('hb_hit', :target, 0, hit_y),
  ya.particle_zoom(0.15, 'hb_hit', :target, 0, 1.8),
  # Four pulses via chained zoom steps rather than a distortion, which can't cycle back through the
  # same state repeatedly. Timed to match the beam's thickness pulse so they read as one effect.
  *4.times.flat_map do
    [ya.particle_zoom(0.18, 'hb_hit', :target, 1.8, 1.35),
     ya.particle_zoom(0.18, 'hb_hit', :target, 1.35, 1.8)]
  end,
  ya.parallel(
    ya.particle_zoom(0.3, 'hb_hit', :target, 1.8, 0),
    ya.opacity_change(0.3, 'hb_hit', 255, 0)
  ),
  ya.dispose_sprite('hb_hit')
)

# prefix: is required here: three impact bursts in the same animation would otherwise collide on
# sprite names in the resolver.
animation_target = ya.player(
  ya.parallel(create_orb, create_ray, create_hit),
  ya.resolved(
    ya.parallel(
      orb_animation,
      ray_animation,
      hit_animation,
      # The beam connects at 0.30s (0.18 start + 0.12 to establish); everything below is timed from
      # there and stays within the 1.90s shot.
      ya.player(ya.wait(beam_start + beam_grow), ya.sprite_shake(1.55, :target, 6, 12)),
      ya.player(ya.wait(beam_start + beam_grow), ya.target_lunge(0.35, -12, 0)),
      ya.impact_burst(:target, delay: 0.40, count: 14, duration: 0.4, radius: 58,
                      tone: [1, 0.58, 0.22], prefix: 'hb_a'),
      ya.impact_burst(:target, delay: 0.95, count: 14, duration: 0.4, radius: 58,
                      tone: [1, 0.58, 0.22], prefix: 'hb_b'),
      ya.impact_burst(:target, delay: 1.50, count: 16, duration: 0.45, radius: 66,
                      tone: [1, 0.58, 0.22], prefix: 'hb_c')
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/hyper_beam'),
    ya.parallel(
      ya.player(ya.wait(beam_start), ya.user_lunge(0.3, -10, 0)),
      ya.player(ya.wait(beam_start), ya.sprite_shake(beam_end - beam_start, :user, 4, 9)),
      # step is the duration of a single oscillation, not the whole shake. Light but sustained: the
      # beam vibrates rather than strikes; amplitude 3 matches the reduced tier used elsewhere
      # (Bulldoze, Earth Power).
      ya.player(ya.wait(beam_start + beam_grow), ya.battle_screen_shake(14, 0.1, 3))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:hyper_beam, :first_use, animation_user, animation_target)
