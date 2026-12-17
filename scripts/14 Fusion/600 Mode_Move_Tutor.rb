module PFM
  class Pokemon
    module RemindableSkillsPatch
      attr_accessor :fusion_moves

      # Extended remindable_skills with custom modes:
      #   3 = tutor moves only
      #   4 = fusion-inherited moves only
      #   other = delegate to PSDK original (modes 0/1/2)
      # @param mode [Integer]
      # @return [Array<Symbol>]
      def remindable_skills(mode = 0)
        if mode == 3
          moves = data.move_set.select(&:tutor_learnable?).map(&:move)
          return (moves - skills_set.map(&:db_symbol)).uniq
        end

        if mode == 4
          fusion_move_list = @fusion_moves || []
          moves = fusion_move_list.map do |fusion_move|
            next data_move(fusion_move).db_symbol if fusion_move.is_a?(Integer)

            next fusion_move
          end
          return (moves - skills_set.map(&:db_symbol)).uniq
        end

        return super(mode)
      end
    end
    prepend RemindableSkillsPatch
  end
end