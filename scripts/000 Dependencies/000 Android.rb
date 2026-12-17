module Android
  module_function

  def android_platform?
    RUBY_PLATFORM.include?("android")
  end


  def android_ui_shortcut
    if android_platform?
      return UI::JKeyBinding
    else
      binding = $options&.keyboard_binding
      if binding.nil? || binding == true
        return UI::KeyShortcut
      else
        return UI::JKeyBinding
      end
    end
  end

end