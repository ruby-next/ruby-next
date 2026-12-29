require_relative "../../spec_helper"

using RubyNext

describe "Array search with offset" do
  it "searches forward from an inclusive index" do
    a = [1, 2, 1, 2]
    a.index(1, offset: 1).should == 2
    a.find_index(2, offset: -2).should == 3
    a.index(1, offset: 4).should == nil
    a.find_index(1, offset: -5).should == nil
    a.index(nil, offset: 0).should == nil
  end

  it "searches backward from an inclusive index" do
    a = [1, 2, 1, 2]
    a.rindex(2, offset: -2).should == 1
    a.rindex(1, offset: 4).should == 2
    a.rindex(1, offset: -5).should == nil
    [].rindex(nil, offset: 0).should == nil
  end

  it "yields only the requested elements and returns original indexes" do
    a = [1, 2, 3, 2]
    a.index(offset: 2) { |n| n.even? }.should == 3
    a.find_index(offset: -2).each { |n| n.even? }.should == 3
    a.rindex(offset: 2).each { |n| n.even? }.should == 1
    a.rindex(offset: 2).to_a.should == [3, 2, 1]
  end

  it "coerces offsets with to_int" do
    [1, 2].index(2, offset: 1.5).should == 1
    -> { [1].index(1, offset: nil) }.should raise_error(TypeError)
    -> { [1].rindex(1, offset: "1") }.should raise_error(TypeError)
    -> { [1].index(1, offset: 2**100) }.should raise_error(RangeError)
  end

  it "preserves ordinary searches and distinguishes nil from an omitted value" do
    [1, 2].index { |n| n.even? }.should == 1
    [false, nil].rindex(nil, offset: 1).should == 1
    [false, nil].find_index(false, offset: 0).should == 0
    [{a: 1}].index({a: 1}).should == 0
  end
end
