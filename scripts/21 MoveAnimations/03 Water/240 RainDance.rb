ya = Yuki::Animation
# Rain Dance — no dedicated move animation: the weather change plays UI::WeatherSprite::RainAnimation
# instead (triggered by WeatherChangeHandler), the same one replayed every turn while it rains.
# An empty animation is still registered, otherwise PSDK would fall back to the generic move animation.
Battle::MoveAnimation.register_specific_animation(:rain_dance, :first_use, ya.wait(0), ya.wait(0))
