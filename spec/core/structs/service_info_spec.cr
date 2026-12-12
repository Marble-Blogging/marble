require "../../spec_helper"
require "../../../src/core/structs/service_info"

describe Marble::Core::Structs::ServiceInfo do
  it "serializes service metadata and escapes the service name" do
    info = Marble::Core::Structs::ServiceInfo.new("Marble \"API\"")
    body = JSON.parse(info.to_json)

    body["status"].as_s.should eq("ok")
    body["service"].as_s.should eq("Marble \"API\"")
    body["version"].as_s.should eq(Marble::VERSION)
    body["dependencies"].as_h.should be_empty
  end
end
