ya = Yuki::Animation
# Sunny Day — no dedicated move animation: the weather transition animation carries it instead.
# See 13 Rock/201 Sandstorm.rb for the full mechanism. Here it's UI::WeatherSprite::SunnyAnimation,
# triggered by the WeatherChangeHandler.
Battle::MoveAnimation.register_specific_animation(:sunny_day, :first_use, ya.wait(0), ya.wait(0))
