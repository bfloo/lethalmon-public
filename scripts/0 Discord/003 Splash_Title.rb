class Scene_Title
  private

  # Function that creates the PSDK splash
  def psdk_splash_initialize
    Discord::RichPresence.start
    @background = Sprite.new(@viewport)
    @background.opacity = 0
    @background.load('splash', :title)
    @current_state = :title_animation
    create_splash_animation('nintendo')
  end
end