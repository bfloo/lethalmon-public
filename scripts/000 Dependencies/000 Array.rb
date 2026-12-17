class Array
  # Creates a hash where the keys are the result of running the block on each element,
  # and the values are the elements themselves.
  #
  # @yield [elem] Gives each element to the block.
  # @yieldreturn [Object] The value to use as the key in the resulting hash.
  # @return [Hash] A hash mapping block return values to elements.
  #
  # @example
  #   [1, 2, 3].index_by { |n| n * 2 }
  #   # => {2 => 1, 4 => 2, 6 => 3}
  def index_by
    each_with_object({}) { |elem, hash| hash[yield(elem)] = elem }
  end
end
