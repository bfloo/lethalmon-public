# Manette tactile qui disparaît (retour d'arrière-plan puis appui sur la roue) : à la moindre
# erreur Ruby, le guard de LiteRGSS::TouchOverlay coupe toute la manette jusqu'au relancement et
# n'écrit l'erreur que sur stderr (last_stdout.log, illisible sur la version joueurs, vidé au
# relancement). Ici l'erreur et sa pile partent aussi sur stdout, que logcat reçoit (tag
# com.scorbutics.rubyvm), et la manette est reconstruite au lieu de rester coupée.
if PSDK_PLATFORM == :android && defined?(LiteRGSS::TouchOverlay)
  module AndroidTouch
    # Reconstructions permises par session : une erreur qui revient à chaque image finit par
    # laisser la manette coupée, comme avant
    MAX_REBUILDS = 5

    module_function

    # @param error [StandardError] erreur attrapée par le guard du moteur
    def report_overlay_error(error)
      puts "[TouchOverlay] error: #{error.class}: #{error.message}"
      error.backtrace&.first(10)&.each { |line| puts "[TouchOverlay]   #{line}" }
    end

    # Reconstruit la manette que le guard vient de couper (Overlay#build : images, disposition)
    # @param overlay [LiteRGSS::TouchOverlay::Overlay]
    def rebuild_overlay(overlay)
      return if overlay.nil? || overlay.enabled? || LiteRGSS::TouchOverlay.game_has_touch_controls?

      @rebuilds = (@rebuilds || 0) + 1
      return puts('[TouchOverlay] too many errors, gamepad left off') if @rebuilds > MAX_REBUILDS

      overlay.send(:build)
      puts "[TouchOverlay] gamepad rebuilt (#{@rebuilds}/#{MAX_REBUILDS})"
    rescue StandardError => e
      report_overlay_error(e)
      overlay.disable rescue nil
    end

    module OverlayGuard
      def guard(overlay)
        yield
      rescue StandardError => e
        AndroidTouch.report_overlay_error(e)
        # Le guard du moteur garde la main sur la coupure (stderr, touches relâchées)
        super(overlay) { raise e }
        AndroidTouch.rebuild_overlay(overlay)
      end
    end
    Overlay.singleton_class.prepend(OverlayGuard)
  end
end
