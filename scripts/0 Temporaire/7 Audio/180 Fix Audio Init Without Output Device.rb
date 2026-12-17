# FMODDriver#initialize calls FMOD::System.init, which raises FMOD::Error when FMOD cannot open any
# audio output: FmodError 51 (Error initializing output device) on a PC without an active playback
# device (no speakers/headset plugged, device disabled, some remote sessions). Audio.__init__ runs
# at the very start of rgss_main, before the window opens: the game closed right away, on the title
# side, with nothing on screen (1.7.2 Windows, scene NilClass).
#
# Fix: if the init fails, FMOD is started again on its NOSOUND output. The game runs silently with
# the same driver, so every Audio call keeps working. If even that fails, the silent base driver
# is used.
module FixAudioInitWithoutOutputDevice
  # Globally initialize the audio module (after all driver has been chosen and the game was loaded)
  def __init__
    super
  rescue StandardError => e
    raise unless Object.const_defined?(:FMOD) && e.is_a?(FMOD::Error)

    log_error("Audio disabled, FMOD could not open an output device: #{e.message}")
    begin
      FMOD::System.setOutput(FMOD::OUTPUTTYPE::NOSOUND)
      super
    rescue FMOD::Error => e
      log_error("FMOD NOSOUND output failed too, falling back to the silent driver: #{e.message}")
      @driver = Audio::DriverBase.new
    end
  end
end

Audio.singleton_class.prepend(FixAudioInitWithoutOutputDevice)
