module PFM
  class Pokemon
    module RandomMoves
      # Check if the Pokemon can learn a new skill and make it learn the skill
      # @param silent [Boolean] if the skill is automatically learnt or not (false = show skill learn interface & messages)
      # @param level [Integer] The level to check in order to learn the moves (<= 0 = evolution)
      def check_skill_and_learn(silent = false, level = @level)
        return super unless moves_randomized?

        learn_move = proc do |db_symbol|
          next if skill_learnt?(db_symbol)
          next GamePlay.open_move_teaching(self, db_symbol) unless silent

          @skills_set << PFM::Skill.new(db_symbol)
          @skills_set.shift if @skills_set.size > 4
          @skill_learnt << db_symbol unless @skill_learnt.include?(id) || @skill_learnt.include?(db_symbol)
        end

        if level <= 0
          data.move_set.select(&:evolution_learnable?).each do |move|
            learn_move.call(randomize_move(data_move(move.move)))
          end
        else
          data.move_set.select { |move| move.level_learnable? && move.level == level }.each do |move|
            learn_move.call(randomize_move(data_move(move.move), level))
          end
        end
      end

      # Learn a new skill
      # @note Only the moves of the initial moveset are randomized here (see #moves_initialize): a TM, a tutor,
      #   the move reminder or the Fusion teach exactly the move they show, which may already be a randomized one
      # @param db_symbol [Symbol] db_symbol of the move in the database
      # @return [Boolean, nil] true = learnt, false = already learnt, nil = couldn't learn
      def learn_skill(db_symbol)
        # Once the 4 slots are taken, nothing more is learnt: no need to draw a random move for it
        return super if !@randomizing_initial_moves || @skills_set.size >= 4

        return super(randomize_move(data_move(db_symbol)))
      end

      # Get the list of all the skill the Pokemon can learn again
      # @param mode [Integer] Define the moves that can be learnt again :
      #   1 = breed_moves + learnt + potentially_learnt
      #   2 = all moves
      #   other = learnt + potentially_learnt
      # @return [Array<Symbol>]
      def remindable_skills(mode = 0)
        return super unless moves_randomized?

        if randomizer_properties[:moves].nil? || randomizer_properties[:moves].empty?
          move_set = data.move_set
          level = mode == 2 ? Float::INFINITY : @level

          moves = move_set.select { |move| move.level_learnable? && level >= move.level }.map(&:move)
          moves.concat(move_set.select { |move| move.breed_learnable? || move.evolution_learnable? }.map(&:move)) if mode == 1 || mode == 2

          randomizer_properties[:moves] = moves.map { |m| randomize_move(data_move(m)) }.uniq
        end

        moves = Array(randomizer_properties[:moves]).dup
        moves.concat(@skill_learnt.map { |move| move.is_a?(Integer) ? data_move(move).db_symbol : move })

        return (moves - skills_set.map(&:db_symbol)).uniq
      end

      # Load the skill from an Array
      # @param skills [Array] the skills array (containing IDs or Symbols)
      def load_skill_from_array(skills)
        return super unless moves_randomized?

        skills.each_with_index do |skill, j|
          next skills_set[j] = nil if skill == :__remove__
          next if skill == 0 || skill == :__undef__ || skill.is_a?(String)

          skill = randomize_move(data_move(skill))
          replace_skill_index(j, skill)
        end
        skills_set.compact!
      end

      # Tell if the moves of this Pokemon are randomized
      # @return [Boolean]
      def moves_randomized?
        return PFM.game_state.randomizer.moves.enabled? && !randomizer_exempt?
      end

      private

      # Initialize the move set, randomizing each move learnt by level (see #learn_skill)
      # @param opts [Hash] Hash describing optional value you want to assign to the Pokemon
      def moves_initialize(opts)
        return super unless moves_randomized?

        @randomizing_initial_moves = true
        super
      ensure
        remove_instance_variable(:@randomizing_initial_moves) if instance_variable_defined?(:@randomizing_initial_moves)
      end

      # Get a random move from the move pool, the strong moves being rarer at low level (see RandomMoves.weight)
      # @param move [Studio::Move] the move to randomize
      # @param level [Integer] level at which the move is learnt
      # @return [Symbol] db_symbol of the move sampled
      def randomize_move(move, level = @level)
        rng = Random.new(PFM.game_state.randomizer.seed ^ @id ^ move.id)

        return RandomMoves.weighted_sample(level, rng).db_symbol
      end

      # Get the move pool, which is all the moves in the game except those in Set SHOULD_NOT_BE_SELECTED
      # @return [Array<Studio::Move>] the move pool
      def move_pool
        return RandomMoves.move_pool
      end

      # Move pool built once: the data doesn't change in game, and it must not live on the Pokemon (saved)
      # @return [Array<Studio::Move>]
      def self.move_pool
        @move_pool ||= each_data_move.reject { |move| SHOULD_NOT_BE_SELECTED.include?(move.db_symbol) }.freeze
      end

      # Power from which a move counts as strong
      STRONG_POWER = 100
      # Strong moves without power: OHKO moves are added by their battle engine method
      STRONG_STATUS_MOVES = %i[dark_void geomancy].freeze
      # Weight of a strong move at level 1 (a normal move weighs 1)
      STRONG_MIN_WEIGHT = 0.2
      # Level from which a strong move weighs as much as the others
      STRONG_FULL_WEIGHT_LEVEL = 40

      # Tell if a move is strong (power >= 100, OHKO, Dark Void, Geomancy)
      # @param move [Studio::Move]
      # @return [Boolean]
      def self.strong_move?(move)
        return move.power >= STRONG_POWER || move.battle_engine_method == :s_ohko || STRONG_STATUS_MOVES.include?(move.db_symbol)
      end

      # Weight of the strong moves at a level: rises linearly from STRONG_MIN_WEIGHT to 1 at STRONG_FULL_WEIGHT_LEVEL
      # @param level [Integer]
      # @return [Float]
      def self.weight(level)
        progress = level.to_i.clamp(0, STRONG_FULL_WEIGHT_LEVEL).fdiv(STRONG_FULL_WEIGHT_LEVEL)
        return (STRONG_MIN_WEIGHT + (1 - STRONG_MIN_WEIGHT) * progress).round(2)
      end

      # Draw a move of the pool according to the weights of the level
      # @param level [Integer]
      # @param rng [Random]
      # @return [Studio::Move]
      def self.weighted_sample(level, rng)
        cumulated = cumulated_weights(weight(level))
        target = rng.rand * cumulated.last
        return move_pool[cumulated.bsearch_index { |sum| sum > target }]
      end

      # Cumulated weights of the pool for a strong move weight, built once per weight
      # @param strong_weight [Float]
      # @return [Array<Float>]
      def self.cumulated_weights(strong_weight)
        @cumulated_weights ||= {}
        return @cumulated_weights[strong_weight] ||= begin
          sum = 0.0
          move_pool.map { |move| sum += strong_move?(move) ? strong_weight : 1 }.freeze
        end
      end
    end
  end
end

PFM::Pokemon.prepend(PFM::Pokemon::RandomMoves)
