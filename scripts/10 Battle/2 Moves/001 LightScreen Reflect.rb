module Battle
  module Effects
    # Class managing Light Screen move effect
    class LightScreen < PositionTiedEffectBase
      # Function called when the effect has been deleted from the effects handler
      def on_delete
        # Affiche un message vide, autant supprimé cela que d'afficher un message vide
        #@logic.scene.display_message_and_wait(parse_text(18, message_id + @bank.clamp(0, 1)))
      end
    end
  end
end