# frozen_string_literal: true

RubyNext::Core.patch MatchData, method: :integer_at, version: "4.1" do
  <<-'RUBY'
def integer_at(index, base = 10)
  unless Integer === index || String === index || Symbol === index
    raise IndexError, "undefined group name reference: #{index}"
  end

  # Some runtimes return the full match for self[-size].
  capture = self[index] unless Integer === index && index <= -size
  unless Integer === base
    raise TypeError, "no implicit conversion into Integer" unless base.respond_to?(:to_int)
    base = base.to_int
    raise TypeError, "can't convert to Integer" unless Integer === base
  end
  raise ArgumentError, "invalid radix #{base}" if base < 0
  capture.to_i(base) if capture
end
  RUBY
end
