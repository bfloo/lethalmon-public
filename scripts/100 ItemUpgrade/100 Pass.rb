module Pass
  module_function

  META = {
    PASS: [
      {
        db_symbol: :pass_surf,
        available: false,
        bought: false
      },
      {
        db_symbol: :passe_force,
        available: false,
        bought: false
      },
      {
        db_symbol: :passe_coupe,
        available: false,
        bought: false
      },
      {
        db_symbol: :passe_eclateroc,
        available: false,
        bought: false
      },
      {
        db_symbol: :passe_cascade,
        available: false,
        bought: false
      },
      {
        db_symbol: :passe_escalade,
        available: false,
        bought: false
      }
    ]
  }

  def init_pass
    $lethalmon_state[:buyable_pass] = randomize_pass(META[:PASS].map(&:dup), 2)
    puts Pass.get_buyable_pass
  end

  def randomize_pass(pass, count)
    unavailable = pass.select { |p| !p[:available] }

    selected = unavailable.sample(count)

    pass.each do |p|
      p[:available] = true if selected.include?(p)
    end

    pass
  end

  def get_buyable_pass
    db_symbol_pass = []
    buyable_pass = $lethalmon_state[:buyable_pass].select { |b| b[:available] && !b[:bought]}
    buyable_pass.each { |b| db_symbol_pass << b[:db_symbol]}
    db_symbol_pass
  end

  def got_all_pass?
    $lethalmon_state[:buyable_pass].all? do |pass|
      $bag.has_item?(pass[:db_symbol])
    end
  end

  def got_available_pass?
    for pass in $lethalmon_state[:buyable_pass]
      next unless pass[:available]
      return false unless pass[:bought]
    end
    return true
  end

end

class Interpreter

  def open_pass_shop
    buyable_pass = Pass.get_buyable_pass
    puts buyable_pass
    open_shop(buyable_pass, show_background: true)

    pass_items = $lethalmon_state[:buyable_pass].select { |p| p[:available] }

    pass_items.each do |pass|
      if $bag.has_item?(pass[:db_symbol])
        pass[:bought] = true
      end
    end
  end

end
