ya = Yuki::Animation
# Trick Room — the room-warping visual is a persistent field effect (see
# `scripts/10 Battle/6 MoveAnimation/230 FieldEffectSprite.rb` and `235 TrickRoomFieldAnimation.rb`)
# that appears once the effect is applied and stays for its whole duration. This file only plays
# the sound and a screen shake marking the moment the room flips, right before that decor appears.
animation_target = ya.wait(0.1)

animation_user = ya.player(
  ya.se_play('moves/trick_room'),
  ya.wait(0.7),
  # Global effect, so it belongs on the user's side only — the engine would duplicate it if it
  # were declared on the target side.
  ya.battle_screen_shake(4, 0.06, 4)
)

Battle::MoveAnimation.register_specific_animation(:trick_room, :first_use, animation_user, animation_target)
