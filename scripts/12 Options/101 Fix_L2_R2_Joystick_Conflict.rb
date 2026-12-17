module GamePlay
  class KeyBinding < BaseCleanUpdate::FrameBalanced
    # L2/R2 share PSDK's default joystick-button values (-7/-8) with SELECT/START, which made the
    # KeyBinding conflict check wrongly report SELECT/START as "already assigned to L2/R2" (and
    # made their Association icon show SELECT/START's glyph) as soon as L2/R2 got exposed in the
    # KeyBinding UI. Clearing their button slot removes the false conflict/shared icon; the player
    # can still capture a real controller button for them like any other key.
    Input::Keys[:L2][4] = nil
    Input::Keys[:R2][4] = nil
  end
end

module Input
  # Snapshot of the shipped Input::Keys values, taken at script load time (before any save gets
  # loaded, and after the nil assignment above), used by the KeyBinding UI's "reset to default"
  # action (see "50 UI/006 Options/050 KeyBinding_Pages.rb") to restore a single key's binding.
  #
  # Guarded so a script reload (dev hot-reload, F12 soft reset, ...) can't recapture this from the
  # already-mutated current state instead of the real factory defaults.
  DEFAULT_KEYS_SNAPSHOT = Keys.transform_values(&:dup).freeze unless const_defined?(:DEFAULT_KEYS_SNAPSHOT)
end

module UI
  # Two related Association-icon fixes for the KeyBinding UI's second page:
  #
  # - L2/R2 have no joystick button by default (see above), which makes their icon show a generic
  #   "unbound" placeholder instead of anything recognizable. Show a static "LT"/"RT" icon (glyphs
  #   that already exist in key_short_xbox.png, id 13/12) whenever no real button is captured yet;
  #   as soon as a player captures an actual controller button for them, this steps aside and the
  #   normal button-based icon takes over, exactly like any other key.
  #
  # - SELECT/START still sit on PSDK's vanilla button numbers (6/7), which the KeyIndex table maps
  #   to the very same "RT"/"L circle" cells L2/R2 used to (coincidentally) share with them before
  #   L2/R2's button slot got cleared - e.g. R2's new static icon above still visually collides
  #   with SELECT's. Give them their own dedicated cells instead (id 16/17, the two placeholder
  #   cells right after the existing icons in key_short_xbox.png) so they're visually independent
  #   of L2/R2. The art for those two cells is expected to be added later (in both
  #   key_short_xbox.png and key_short_xbox_grey.png); wiring it up now means no further code
  #   change will be needed once it's drawn.
  class JKeyBinding
    # Guarded so a script reload can't re-alias the already-overridden find_key onto itself
    # (which would recurse forever the next time an icon needs to be drawn).
    alias_method :find_key_without_axis_keys, :find_key unless method_defined?(:find_key_without_axis_keys)

    def find_key(key)
      case key
      when :L2, :R2
        key_val = Input::Keys[key].last
        return find_key_without_axis_keys(key) if key_val && key_val < 0

        return set_rect_div(key == :L2 ? 5 : 4, 1, 8, 5) # LT : RT
      when :SELECT
        return set_rect_div(0, 2, 8, 5) # dedicated Select icon (cell id 16)
      when :START
        return set_rect_div(1, 2, 8, 5) # dedicated Start icon (cell id 17)
      end

      find_key_without_axis_keys(key)
    end
  end
end
