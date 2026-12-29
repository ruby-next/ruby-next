# frozen_string_literal: true

%i[index find_index rindex].each do |method|
  supported = begin
    [1].public_send(method, 1, offset: 0) == 0
  rescue ArgumentError
    false
  end

  reverse = method == :rindex
  RubyNext::Core.patch Array, method: method, version: "4.1", supported: supported, core_ext: :prepend do
    <<-RUBY
def #{method}(*args, **options, &block)
  return super(*args) if options.empty?
  return super unless options.key?(:offset)
  raise ArgumentError, "wrong number of arguments (given \#{args.size}, expected 0..1)" if args.size > 1
  warn "given block not used" if !args.empty? && block

  # An enumerator must also work outside the scope of the refinement.
  search = lambda do |&predicate|
    offset = options.fetch(:offset)
    raise ArgumentError, "unknown keyword: \#{(options.keys - [:offset]).first.inspect}" if options.size > 1
    unless Integer === offset
      raise TypeError, "no implicit conversion into Integer" unless offset.respond_to?(:to_int)
      offset = offset.to_int
      raise TypeError, "can't convert to Integer" unless Integer === offset
    end
    raise RangeError, "offset out of range" if offset.bit_length >= 0.size * 8
    offset += length if offset < 0

    while offset >= 0
      #{reverse ? "offset = length - 1 if offset >= length" : "break if offset >= length"}
      #{"break if offset < 0" if reverse}
      element = self[offset]
      found = args.empty? ? predicate.call(element) : element.equal?(args.first) || element == args.first
      return offset if found
      offset #{reverse ? "-=" : "+="} 1
    end
    nil
  end

  return search.call(&block) if block || !args.empty?
  Enumerator.new { |y| search.call { |element| y.yield(element) } }
end
    RUBY
  end
end
