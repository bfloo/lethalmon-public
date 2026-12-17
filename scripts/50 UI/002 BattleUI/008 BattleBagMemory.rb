module GamePlay
  class Battle_Bag
    # Le Bag mémorise déjà la position du curseur d'une ouverture à l'autre
    # (voir GamePlay::Bag#initialize -> $user_data[:psdk_bag]), mais cette
    # mémoire est une simple position dans la liste : si le contenu du sac a
    # changé entre-temps (objet consommé, réordonné...), le curseur peut se
    # retrouver sur un autre objet que celui réellement utilisé au tour
    # précédent. On corrige ça en repositionnant sur le dernier objet de combat
    # utilisé ($bag.last_battle_item_db_symbol) quand il est toujours présent
    # dans la pochette affichée.
    module LastItemMemory
      def initialize(team)
        super
        remembered_index = @item_list.index($bag.last_battle_item_db_symbol)
        @index = remembered_index if remembered_index
      end
    end

    prepend LastItemMemory
  end
end
