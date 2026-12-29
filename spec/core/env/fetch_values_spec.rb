require_relative "../../spec_helper"

using RubyNext

describe "ENV.fetch_values" do
  it "fetches names in order and yields each missing name" do
    key = "RUBY_NEXT_MISSING_#{Process.pid}"
    ENV.fetch_values.should == []
    ENV.fetch_values(key, "PATH", key) { |k| k }.should == [key, ENV["PATH"], key]
    -> { ENV.fetch_values(key) }.should raise_error(KeyError)
    -> { ENV.fetch_values(nil) }.should raise_error(TypeError)
  end
end
