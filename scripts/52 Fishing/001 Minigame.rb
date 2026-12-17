module Fishing
  class Minigame
    # Hauteur de la colonne
    TRACK_HEIGHT = 568.0
    # Hauteur de la proie
    FISH_SIZE = 36.0
    # Position maximale du haut de la proie
    FISH_MAX = TRACK_HEIGHT - FISH_SIZE
    # Cible maximale des déplacements de la proie
    FISH_TARGET_MAX = 548.0
    # Tolérance du test « proie dans la zone »
    ZONE_MARGIN = 4.0
    # La proie n'a pas de cible
    NO_TARGET = -1.0

    # @return [Float] haut de la zone de ligne
    attr_reader :bar_pos
    # @return [Float] hauteur de la zone de ligne
    attr_reader :bar_height
    # @return [Float] haut de la proie
    attr_reader :fish_pos
    # @return [Float] remplissage de la jauge (0..1)
    attr_reader :progress
    # @return [Symbol] :intro, :playing, :caught ou :escaped
    attr_reader :state
    # @return [Integer] frames depuis le début de l'état courant
    attr_reader :state_frame
    # @return [Integer] ligne de fish.png
    attr_reader :look
    # @return [Boolean]
    attr_reader :shiny

    # @param tier [Hash] palier (cf. Fishing::POOLS), avec en plus bar_bonus et loss_multiplier
    # @param settings [Hash] cf. Fishing::MINIGAME
    # @param rng [Random]
    def initialize(tier, settings = MINIGAME, rng = Random.new)
      @settings = settings
      @rng = rng
      @difficulty = tier[:difficulty].to_f
      @motion = tier[:motion] || :mixed
      @look = tier[:look] || 0
      @shiny = tier[:shiny] || false
      @bar_height = (tier[:bar_height] || settings[:bar_height]).to_f + tier[:bar_bonus].to_i
      @progress_loss = settings[:progress_loss] * (tier[:loss_multiplier] || 1)
      @bar_pos = bar_max
      @bar_speed = 0.0
      @fish_pos = FISH_MAX * @rng.rand(settings[:fish_start])
      @fish_speed = 0.0
      @fish_target = NO_TARGET
      @floater_sinker = 0.0
      @progress = settings[:progress_start].to_f
      @perfect = true
      @perfect_armed = false
      @in_zone = fish_in_zone?
      @bounced = false
      change_state(:intro)
    end

    # Update the minigame by one frame
    # @param holding [Boolean] le joueur maintient le bouton
    def update(holding)
      @state_frame += 1
      @bounced = false
      case @state
      when :intro
        change_state(:playing) if @state_frame >= @settings[:intro_frames]
      when :playing
        update_playing(holding)
      end
    end

    # @return [Boolean] partie terminée et animation de fin jouée
    def done?
      return finished? && @state_frame >= outro_frames
    end

    # @return [Boolean] la jauge est pleine ou vide
    def finished?
      return @state == :caught || @state == :escaped
    end

    # @return [Boolean]
    def success?
      return @state == :caught
    end

    # @return [Boolean] la jauge n'a plus baissé depuis la première entrée dans la zone
    def perfect?
      return success? && @perfect
    end

    # @return [Boolean]
    def in_zone?
      return @in_zone
    end

    # @return [Boolean] la zone vient de rebondir sur un bord
    def bounced?
      return @bounced
    end

    # @return [Float] position la plus basse de la zone
    def bar_max
      return TRACK_HEIGHT - @bar_height
    end

    # @return [Float] avancement de l'apparition (0..1)
    def intro_ratio
      return 1.0 unless @state == :intro

      return (@state_frame.to_f / @settings[:intro_frames]).clamp(0.0, 1.0)
    end

    # @return [Float] avancement de la disparition (0..1)
    def outro_ratio
      return 0.0 unless finished?

      return (@state_frame.to_f / outro_frames).clamp(0.0, 1.0)
    end

    # @return [Integer] durée de la disparition
    def outro_frames
      return perfect? ? @settings[:perfect_outro_frames] : @settings[:outro_frames]
    end

    private

    # @param state [Symbol]
    def change_state(state)
      @state = state
      @state_frame = 0
    end

    # @param holding [Boolean]
    def update_playing(holding)
      update_fish
      @in_zone = fish_in_zone?
      update_bar(holding)
      update_progress
    end

    # Déplacement du poisson
    def update_fish
      smooth = @motion == :smooth
      if @rng.rand < @difficulty * (smooth ? 20 : 1) / 4000.0 && (!smooth || @fish_target == NO_TARGET)
        space_below = FISH_TARGET_MAX - @fish_pos
        space_above = @fish_pos
        percent = [99.0, @difficulty + rand_range(10, 45)].min / 100.0
        @fish_target = @fish_pos + rand_range([-space_above, space_below].min, space_below) * percent
      end

      case @motion
      when :floater then @floater_sinker = [@floater_sinker - 0.01, -1.5].max
      when :sinker then @floater_sinker = [@floater_sinker + 0.01, 1.5].min
      end

      if (@fish_pos - @fish_target).abs > 3 && @fish_target != NO_TARGET
        acceleration = (@fish_target - @fish_pos) / (rand_range(10, 30) + (100 - [100.0, @difficulty].min))
        @fish_speed += (acceleration - @fish_speed) / 5.0
      elsif !smooth && @rng.rand < @difficulty / 2000.0
        @fish_target = @fish_pos + (@rng.rand < 0.5 ? rand_range(-100, -51) : rand_range(50, 101))
      else
        @fish_target = NO_TARGET
      end

      if @motion == :dart && @rng.rand < @difficulty / 1000.0
        jump = @difficulty.to_i * 2
        @fish_target = @fish_pos + (@rng.rand < 0.5 ? rand_range(-100 - jump, -51) : rand_range(50, 101 + jump))
      end

      @fish_target = @fish_target.clamp(NO_TARGET, FISH_TARGET_MAX)
      @fish_pos = (@fish_pos + @fish_speed + @floater_sinker).clamp(0.0, FISH_MAX)
    end

    # @return [Boolean]
    def fish_in_zone?
      center = @fish_pos + FISH_SIZE / 2
      return center >= @bar_pos + ZONE_MARGIN && center <= @bar_pos + @bar_height - ZONE_MARGIN
    end

    # Déplacement de la zone : frottement, vitesse max et freinage renforcé à l'inversion
    # @param holding [Boolean]
    def update_bar(holding)
      acceleration = holding ? @settings[:lift] : @settings[:gravity]
      @bar_speed = 0.0 if holding && (@bar_pos == 0 || @bar_pos == bar_max)
      acceleration *= @settings[:reverse_boost] if acceleration * @bar_speed < 0
      acceleration *= @settings[:in_zone_damping] if @in_zone
      old_pos = @bar_pos
      @bar_speed = ((@bar_speed + acceleration) * @settings[:drag]).clamp(-@settings[:max_speed], @settings[:max_speed])
      @bar_pos += @bar_speed
      if @bar_pos > bar_max
        @bar_pos = bar_max
        @bar_speed = -@bar_speed * @settings[:bounce]
        @bounced = old_pos < bar_max
      elsif @bar_pos < 0
        @bar_pos = 0.0
        @bar_speed = -@bar_speed * @settings[:bounce]
        @bounced = old_pos > 0
      end
    end

    # Jauge ; la prise parfaite ne s'arme qu'à la première entrée de la proie dans la zone
    def update_progress
      if @in_zone
        @progress += @settings[:progress_gain]
        @perfect_armed = true
      else
        @progress -= @progress_loss
        @perfect = false if @perfect_armed
      end
      @progress = @progress.clamp(0.0, 1.0)
      if @progress >= 1
        change_state(:caught)
      elsif @progress <= 0
        change_state(:escaped)
      end
    end

    # Entier de [min, max[ (min si l'intervalle est vide, comme Random.Next en C#)
    # @param min [Numeric]
    # @param max [Numeric]
    # @return [Integer]
    def rand_range(min, max)
      min = min.to_i
      max = max.to_i
      return min if max <= min

      return min + @rng.rand(max - min)
    end
  end
end
