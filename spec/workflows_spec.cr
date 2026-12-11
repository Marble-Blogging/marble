require "./spec_helper"
require "yaml"

private def workflow(name : String)
  YAML.parse(File.read(".github/workflows/#{name}.yml"))
end

describe "GitHub Actions" do
  it "runs the suite on changes, manual requests and reusable calls" do
    tests = workflow("test")
    %w(push pull_request workflow_dispatch workflow_call).each do |event|
      tests["on"].as_h.has_key?(event).should be_true
    end
    steps = tests["jobs"]["test"]["steps"].as_a
    steps.compact_map { |step| step["run"]?.try(&.as_s) }.should eq(["make deps", "make test"])
  end

  it "requires successful tests before running the release matrix" do
    jobs = workflow("release")["jobs"]
    jobs["test"]["uses"].as_s.should eq("./.github/workflows/test.yml")
    release = jobs["release"]
    release["needs"].as_s.should eq("test")
    release["if"]?.should be_nil
    release["uses"].as_s.should eq("./.github/workflows/release-target.yml")
  end

  it "checks each archive before upload without repeating the suite" do
    steps = workflow("release-target")["jobs"]["build"]["steps"].as_a
    commands = steps.map { |step| step["run"]?.try(&.as_s) || step["uses"].as_s }
    commands.should_not contain("make test")
    check = commands.index!(&.includes?("bash spec/archive.sh"))
    upload = commands.index!(&.starts_with?("actions/upload-artifact@"))
    check.should be < upload
  end
end
