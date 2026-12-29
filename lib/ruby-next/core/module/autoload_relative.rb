# frozen_string_literal: true

# Keep caller_locations in the generated method so it sees the calling file.
autoload_relative = lambda do |target|
  <<-RUBY
def autoload_relative(name, file)
  file = File.path(file)
  location = caller_locations(1, 1).first
  # JRuby also returns synthetic eval paths from absolute_path.
  base = location.absolute_path || location.path
  if !base || base.start_with?("(", "<", "-")
    raise LoadError, "cannot infer basepath (autoload_relative called without file context)"
  end

  #{target}.autoload(name, File.absolute_path(file, File.dirname(base)))
end
  RUBY
end

RubyNext::Core.patch Module, method: :autoload_relative, version: "4.1" do
  autoload_relative.call("self")
end

RubyNext::Core.patch Kernel, method: :autoload_relative, version: "4.1", refineable: Object,
  supported: Kernel.private_method_defined?(:autoload_relative) do
  autoload_relative.call("self.class") + "private :autoload_relative\n"
end

RubyNext::Core.patch Kernel.singleton_class, method: :autoload_relative, version: "4.1",
  singleton: Kernel, name: "KernelSingletonAutoloadRelative" do
  autoload_relative.call("Object")
end
