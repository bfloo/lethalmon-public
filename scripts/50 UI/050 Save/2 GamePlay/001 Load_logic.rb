module GamePlay
  class Load
    remove_const(:ACTIONS) if const_defined?(:ACTIONS)
    ACTIONS = %i[action_a action_a action_y action_b]

    def update_inputs
      return false unless @signs.first.done?

      rotate_signs if @mode == :rotating
      if Input.trigger?(:A)
        action_a
      elsif Input.trigger?(:B)
        action_b
      elsif Input.trigger?(:Y)
        action_y
      elsif Input.repeat?(:LEFT)
        action_left
      elsif Input.repeat?(:RIGHT)
        action_right
      end
    end
  end
end
