require_relative "../../spec_helper"

using RubyNext

autoload_relative :RubyNextRelative, "relative"
Kernel.autoload_relative :RubyNextExplicitRelative, "relative"

class RubyNextRelativeLoader
  def register
    autoload_relative :Example, "example"
  end
end

describe "Kernel#autoload_relative" do
  it "registers a constant from an instance method" do
    RubyNextRelativeLoader.new.register.should == nil
    RubyNextRelativeLoader.autoload?(:Example).should == File.expand_path("example", __dir__)
  end

  it "registers top-level constants with implicit and explicit receivers" do
    path = File.expand_path("relative", __dir__)
    Object.autoload?(:RubyNextRelative).should == path
    Object.autoload?(:RubyNextExplicitRelative).should == path
  ensure
    Object.send(:remove_const, :RubyNextRelative)
    Object.send(:remove_const, :RubyNextExplicitRelative)
  end
end
