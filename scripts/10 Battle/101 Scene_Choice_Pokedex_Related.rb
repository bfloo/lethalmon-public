module Battle
  class Scene
    # Pokemon related Pokedex update
    # @param pkmn [PFM::Pokemon] pokemon that was just caught
    def update_pokedex_related_infos(pkmn)
      return if $pokedex.creature_caught?(pkmn.id, pkmn.form)

      # L'enregistrement vaut pour toute créature : hors du dex courant, il est
      # routé vers le stockage hors dex par `PFM::Pokedex::RegisterAllCapturesPatch`.
      $pokedex.mark_seen(pkmn.id, pkmn.form, forced: true)
      $pokedex.mark_captured(pkmn.id, pkmn.form)

      return unless $pokedex.enabled?
      # Sécurité supplémentaire pour que l'UI du Dex ne s'affiche pas en cas de capture d'un Pokémon non-présent dans le Pokédex (ex : Zarbi)
      return unless $pokedex.creature_unlocked?(pkmn.db_symbol)

      display_message_and_wait(parse_text(18, 68, PKNAME[0] => pkmn.name))
      GamePlay.open_dex_to_show_pokemon(pkmn)
    end
  end
end