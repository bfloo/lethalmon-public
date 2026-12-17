ya = Yuki::Animation
# Hail — no dedicated move animation: the weather animation carries it instead.
# See 13 Rock/201 Sandstorm.rb for the full explanation. Here the visual is
# UI::WeatherSprite::HailAnimation, triggered by the WeatherChangeHandler.
Battle::MoveAnimation.register_specific_animation(:hail, :first_use, ya.wait(0), ya.wait(0))
