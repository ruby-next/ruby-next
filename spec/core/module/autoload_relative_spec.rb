require_relative "../../spec_helper"

using RubyNext

module RubyNextAutoloadSpecs
  autoload_relative :Relative, "fixtures/relative"
end

describe "Module#autoload_relative" do
  it "loads the file relative to the caller on first access" do
    RubyNextAutoloadSpecs.autoload?(:Relative).should == File.expand_path("fixtures/relative", __dir__)
    RubyNextAutoloadSpecs::Relative.should == :loaded
  end

  it "accepts a path object on an explicit receiver" do
    mod = Module.new
    path = mock("path")
    path.should_receive(:to_path).and_return("../other")
    mod.autoload_relative(:Other, path).should == nil
    mod.autoload?(:Other).should == File.expand_path("../other", __dir__)
  end

  it "requires file context" do
    -> { Kernel.eval('Module.new.autoload_relative :Other, "other"') }.should raise_error(LoadError)
  end
end
