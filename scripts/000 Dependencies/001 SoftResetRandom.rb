module ForceResetRandom
  def main
    srand
    super
  end
end

Yuki::SoftReset.prepend(ForceResetRandom)