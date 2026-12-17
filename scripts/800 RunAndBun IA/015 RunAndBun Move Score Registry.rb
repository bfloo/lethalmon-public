module Battle
  module AI
    # Registry for additive scores that are specific to a move implementation.
    #
    # Entries are looked up by db_symbol first, then by be_method, because PSDK shares generic
    # be_methods between many moves (s_basic, s_status, s_self_stat, s_bind, s_heal...).
    # The block is evaluated with instance_exec on the AI (self is the RunAndBun instance) and
    # receives (move, user, target).
    #
    # Kinds:
    #   :status            direct score of a status move (nil falls back to the generic status score)
    #   :total             direct total score of a move (nil falls back to the generic scoring)
    #   :bonus             damaging move: bonus added to the common offensive scoring
    #   :bonus_unless_best same as :bonus but ignored when the move is the highest damaging move
    #   :bonus_unrolled    same as :bonus but the move is never considered the highest damaging move
    # A block returning RunAndBun::RNB_NEVER (-20) forces the final score to -20.
    class RunAndBunMoveScore
      Entry = Struct.new(:kind, :block)
      @scores = {}

      class << self
        def register(*keys, kind: :status, &block)
          entry = Entry.new(kind, block)
          keys.each { |key| @scores[key] = entry }
        end

        def entry_for(move)
          @scores[move.db_symbol] || @scores[move.be_method]
        end
      end
    end
  end
end
