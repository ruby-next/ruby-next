# frozen_string_literal: true

RubyNext::Core.patch ENV.singleton_class, method: :fetch_values, singleton: ENV, version: "4.1" do
  <<-'RUBY'
def fetch_values(*names, &block)
  names.map { |name| fetch(name, &block) }
end
  RUBY
end
