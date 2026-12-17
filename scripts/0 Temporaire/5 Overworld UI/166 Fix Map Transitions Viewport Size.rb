# Fix transitions circulaire et dirigée de changement de map décentrées (#18) : leur
# sprite est posé dans le viewport du jeu mais dimensionné sur la fenêtre entière
# (Graphics.width/height). Dès que la fenêtre dépasse le jeu (téléphone, plein écran PC),
# le cercle se centrait sur la fenêtre, décalé de viewport_offset par rapport au joueur.
# On dimensionne sur le viewport utilisé, comme take_map_snapshot pour la transition BW.
module Yuki
  module Transitions
    module_function

    # @param viewport [Viewport, nil]
    # @return [Array<Integer>] largeur et hauteur de la zone où dessiner la transition
    def transition_area_size(viewport)
      return [Graphics.width, Graphics.height] unless viewport.is_a?(Viewport)

      return [viewport.rect.width, viewport.rect.height]
    end

    def circular(direction = -1)
      viewport = $scene.viewport
      width, height = transition_area_size(viewport)
      sp1 = ShaderedSprite.new(viewport || Graphics.window)
      sp1.bitmap = Texture.new(width, height)
      sp1.shader = shader = Shader.create(:yuki_circular)
      shader.set_float_uniform('xfactor', sp1.bitmap.width.to_f / (h = sp1.bitmap.height))
      0.upto(NB_Frame) do |i|
        yield(i, sp1) if block_given?
        j = (direction == 1 ? i : NB_Frame - i)
        shader.set_float_uniform('r4', (r = (j / NB_Frame.to_f))**2)
        shader.set_float_uniform('r3', ((r * h - 10) / h)**2)
        shader.set_float_uniform('r2', ((r * h - 20) / h)**2)
        shader.set_float_uniform('r1', ((r * h - 30) / h)**2)
        update_graphics_60_fps
      end
      sp1.shader = shader = nil
      dispose_sprites(sp1)
    end

    def directed(direction = -1)
      viewport = $scene.viewport
      w = transition_area_size(viewport).first
      w2 = w * 2.0
      gp = $game_player
      dx = gp.direction.between?(4, 6) ? w2 / NB_Frame : 0
      dy = dx == 0 ? w2 / NB_Frame : 0
      dx *= -1 if gp.direction == 6
      dy *= -1 if gp.direction == 2
      d = gp.direction * direction
      sp1 = ShaderedSprite.new(viewport || Graphics.window)
      sp1.bitmap = Texture.new(w, w2.to_i)
      sp1.shader = Shader.create(:yuki_directed)
      sp1.shader.set_float_array_uniform('yval', Array.new(10) { |i| (w + 10 * i) / w2 })
      # Processing
      sp1.set_origin(w / 2, w)
      sp1.angle = Directed_Angles[d]
      sp1.set_position(Directed_X[d] * w / 2, Directed_Y[d] * w / 2)
      NB_Frame.times do |i|
        yield(i, sp1) if block_given?
        sp1.set_position(sp1.x + dx, sp1.y + dy)
        update_graphics_60_fps
      end
      sp1.shader = nil
      dispose_sprites(sp1)
    end
  end
end
