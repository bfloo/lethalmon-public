module PFM
  class GameState
    on_expand_global_variables(:vente_ball_v2_socket_fix) do
      wrong_socket_order = bag.get_order(1)
      next unless wrong_socket_order.include?(:vente_ball_v2)

      wrong_socket_order.delete(:vente_ball_v2)
      right_socket_order = bag.get_order(2)
      right_socket_order << :vente_ball_v2 unless right_socket_order.include?(:vente_ball_v2)
    rescue StandardError => e
      log_error("Échec du correctif de poche de vente_ball_v2 : #{e.message}")
    end

    on_expand_global_variables(:celebi_orb_socket_fix) do
      wrong_socket_order = bag.get_order(1)
      next unless wrong_socket_order.include?(CelebiAltars::ORB_ITEM)

      wrong_socket_order.delete(CelebiAltars::ORB_ITEM)
      next unless bag.contain_item?(CelebiAltars::ORB_ITEM)

      right_socket_order = bag.get_order(5)
      right_socket_order << CelebiAltars::ORB_ITEM unless right_socket_order.include?(CelebiAltars::ORB_ITEM)
    rescue StandardError => e
      log_error("CelebiAltars: orb socket fix failed: #{e.message}")
    end
  end
end

