ya = Yuki::Animation
# Sandstorm — no dedicated move animation: the weather system's own animation covers it.
#
# On a successful hit, Battle::Logic::WeatherChangeHandler#weather_change calls
# visual.show_weather_animation(:sandstorm), which plays UI::WeatherSprite::SandStormAnimation —
# the same animation replayed at the end of every turn while the storm lasts. It is already
# full-screen and side-independent, so it needs nothing on top of it.
#
# An empty animation is registered rather than nothing at all: without a registration, PSDK
# would fall back to the generic move animation instead.
Battle::MoveAnimation.register_specific_animation(:sandstorm, :first_use, ya.wait(0), ya.wait(0))
