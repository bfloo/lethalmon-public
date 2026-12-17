# Hello maker!
# If you're reading this, it means you've probably read the HOW TO CREATE A CUSTOM SCRIPT.md file. If not, please have
# a look at it, I (Rey) took a lot of time to write it!
#
#
# I will assume from now on you HAVE read the mentioned file (and have learned Ruby to ).
# Below, you will find an example of something you can do to modify/add new code to PSDK.
# In this example, we're adding a new light to the DynamicLight feature.
# Let's dissect this code:
=begin
NuriYuri::DynamicLight.start do |dl|
dl.add(0, 0, 2, 0, 0, 0.2, type: dl::ScalableDLS)
Le premier 0 = ID du character (0 = le joueur, 1 = l'event n°1 de la map)
Le deuxième 0 = Indexe du graphics utilisé (Présent dans 00001 DynamicLight.rb et dans ce Monkeypatch même)
Le 2 = Indexe de l'animation utilisé (Présent dans 00001 DynamicLight.rb et dans ce Monkeypatch même)
Le troisième 0 = le décalage de l'animation
Le quatrième 0
Le 0.2 = Le niveau de Zoom
Les trois dernières valeurs sont forcément suivi de type: dl::ScalableDLS
(97..99).each { |id| id_light = dl.add(id, 5, 2)} # Light Trou
(100..107).each { |id| id_light = dl.add(id, 3, 2, 0, 0, 1, type: dl::ScalableDLS) } # Light Ladder
end
=end


# @return [Array<Hash>] List of light animation, Hash key are opacity: & zoom: (array of value)


module NuriYuri
  module DynamicLight

    remove_const :LIGHTS
    LIGHTS = [
      [:normal, 'dynamic_light/circle_320'], #0
      [:direction, 'dynamic_light/flash_light_mask', 'dynamic_light/flash_light_color'], #1
      [:normal, 'dynamic_light/circle_96'], #2
      [:normal, 'dynamic_light/wall_light_48'], #3
      [:normal, 'dynamic_light/circle_32_purple'], #4
      [:normal, 'dynamic_light/circle_96_v2'], #5
      [:normal, 'dynamic_light/circle_96_lights'], #6
      [:normal, 'dynamic_light/circle_96_red_lights'], #7
      [:normal, 'dynamic_light/wall_light_48_yellow'], #8
      [:normal, 'dynamic_light/circle_96_purple_lights'], #9
      [:normal, 'dynamic_light/circle_96_purple_lights_v2'], #10
      [:normal, 'dynamic_light/circle_96_zenos'], #11
      [:normal, 'dynamic_light/square_giant'], #12
      [:normal, 'dynamic_light/square_giant_blue'], #13
      [:normal, 'dynamic_light/square_giant_red'],#14
      [:normal, 'dynamic_light/fog_chaleur'],#15
      [:normal, 'dynamic_light/square_giant_black'], #16
      [:normal, 'dynamic_light/ghost_gym_eyes'] #17
    ]
    remove_const :ANIMATIONS
    ANIMATIONS = [
      #0
      { zoom: [1], opacity: [255] },
      #1
      { zoom: Array.new(120) { |i| 0.70 + 0.05 * Math.cos(6.28 * i / 120) },
        opacity: Array.new(120) { |i| 240 + (15 * Math.cos(6.28 * i / 120)).to_i } },
      #2
      { zoom: Array.new(120) { |i| 0.95 + 0.05 * Math.cos(6.28 * i / 120) }, opacity: [255] },
      #3
      {
        zoom: Array.new(120) { |i| 0.95 + 0.05 * Math.cos(6.28 * i / 120) },
        opacity: Array.new(120) { |i| 240 + (15 * Math.cos(6.28 * i / 120)).to_i }
      },
      #4
      {
        zoom: Array.new(120) { |i| 0.95 + 0.05 * Math.cos(6.28 * i / 120) },
        opacity: Array.new(120) { |i| 175 + (25 * Math.cos(6.28 * i / 120)).to_i },
      },
      #5
      { zoom: Array.new(120) { |i| 0.70 + 0.05 * Math.cos(6.28 * i / 120) }, opacity: [150] },
      #6
      { zoom: [0.5], opacity: [150] },
      #7
      { zoom: Array.new(120) { |i| 0.70 + 0.05 * Math.cos(6.28 * i / 120) }, opacity: [150] },
      #8
      { zoom: Array.new(100) { |i| 0.50 + 0.05 * Math.cos(6.28 * i / 100) }, opacity: Array.new(120) { |i| 120 + (50 * Math.cos(6.28 * i / 120)).to_i } },
      #9
      { zoom: [35], opacity: [150] },
      #10
      { zoom: Array.new(120) { |i| 2 + 0.2 * Math.cos(6.28 * i / 120) }, opacity: [150] },
      #11
      { zoom: Array.new(120) { |i| 0.70 + 0.05 * Math.cos(6.28 * i / 120) }, opacity: [255] },
      #12
      { zoom: [35], opacity: [200] },
      #13
      { zoom: [80], opacity: [230] },
      #14
      { zoom: [80], opacity: [240] },
      #15
      { zoom: [35], opacity: [160] },
      #16
      { zoom: [80], opacity: [150] },
      #17
      { zoom: [80], opacity: [250] },
      #18
      { zoom: [2.5],  opacity: Array.new(120) { |i| 175 + (25 * Math.cos(6.28 * i / 120)).to_i } },
      #19
      # opacity doit être proche de 255 : le shader du viewport DynamicLight fait un blend
      # "Subtract" (result = dst * (2*src_alpha_effectif - 1)). En dessous de ~50% d'alpha
      # effectif (opacity_sprite * alpha_image), le résultat est négatif -> clampé à 0 (noir),
      # donc la lumière NE RÉVÈLE RIEN. Avec opacity: [100] (~39%), même cumulé par-dessus la
      # DL "noir" (16,16), on reste sous ~50% -> écran noir malgré la torche. Il faut opacity
      # proche du max pour que le coeur de la torche atteigne s≈1 et révèle vraiment la scène.
      { zoom: [0.5], opacity: [255] },
      #20
      # Identique à l'animation #1 (respiration du zoom 0.65<->0.75, opacité 225<->255) mais sur 100 frame au lieu de 120
      # dl.add(chara_id, light_type, 20, 0, 0, 0.133, type: dl::ScalableDLS)
      { zoom: Array.new(100) { |i| 0.50 + 0.05 * Math.cos(6.28 * i / 100) },
        opacity: Array.new(100) { |i| 180 + (15 * Math.cos(6.28 * i / 100)).to_i } },
      #21
      # plus elle est proche de 255, moins l'écran s'assombrit.
      { zoom: [80], opacity: [130] },
    ]

    # Ajoute un décalage Y réglable par lumière (positif = vers le bas, négatif = vers le haut),
    # en plus du offset fixe (-8 normal / -12 direction) câblé dans le core. Ne casse rien
    # d'existant : @y_offset vaut nil tant qu'on n'y touche pas (traité comme 0).
    # Usage dans un event : id = dl.add(...) ; dl.light_sprite(id).y_offset = -6
    class DynamicLightSprite
      attr_accessor :y_offset

      def update
        @opacity_count = (@opacity_count + 1) % @opacity_list.size
        @zoom_count = (@zoom_count + 1) % @zoom_list.size
        return unless visible

        self.zoom = @zoom_list[@zoom_count]
        self.opacity = @opacity_list[@opacity_count]
        set_position((@character.screen_x * @tile_zoom).floor, (@character.screen_y * @tile_zoom).floor + @offset_y + (@y_offset || 0))
        sub_sprite_update if @sub_sprite
        update_direction if @mode == :direction
      end
    end
  end
end