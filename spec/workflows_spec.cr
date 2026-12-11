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
    jobs["draft"]["needs"].as_s.should eq("test")
    release["needs"].as_s.should eq("draft")
    release["with"]["tag"].as_s.should eq("${{ needs.draft.outputs.tag }}")
    release["permissions"]["contents"].as_s.should eq("write")
    release["if"]?.should be_nil
    release["uses"].as_s.should eq("./.github/workflows/release-target.yml")
  end

  it "checks each archive before upload without repeating the suite" do
    steps = workflow("release-target")["jobs"]["build"]["steps"].as_a
    commands = steps.map { |step| step["run"]?.try(&.as_s) || step["uses"].as_s }
    commands.should_not contain("make test")
    check = commands.index!(&.includes?("bash spec/release/archive.sh"))
    commands.join.should_not contain("actions/upload-artifact")
    upload = commands.index!("bash scripts/publish_release.sh upload")
    check.should be < upload
  end

  it "publishes only after the release matrix succeeds" do
    config = workflow("release")
    config["permissions"]["contents"].as_s.should eq("read")
    publish = config["jobs"]["publish"]
    publish["needs"].as_a.map(&.as_s).should eq(["draft", "release"])
    publish["if"]?.should be_nil
    publish["permissions"]["contents"].as_s.should eq("write")
    config["concurrency"]["cancel-in-progress"].as_bool.should be_false
    steps = publish["steps"].as_a
    config["jobs"]["draft"]["steps"].as_a.first["with"]["fetch-depth"].as_i.should eq(0)
    steps.to_s.should_not contain("actions/download-artifact")
    steps.last["run"].as_s.should eq("bash scripts/publish_release.sh publish")
  end
end
