require "../spec_helper"
require "http/client"
require "../../src/config/parser"
require "../../src/apps/server/routing/root"

describe Marble::Apps::Server::Routing::Root do
  it "preserves the JSON contract of all six application routes" do
    config = Marble::Config::Parser.parse("configs/config.example.yaml")
    info = Marble::Core::Structs::ServiceInfo.new("marble-server")
    Marble::Apps::Server::Routing::Root.new(info, config).attach
    Kemal.config.setup
    server = HTTP::Server.new(Kemal.config.handlers)
    address = server.bind_tcp("127.0.0.1", 0)
    spawn { server.listen }

    service = {status: "ok", service: "marble-server", version: Marble::VERSION, dependencies: {} of String => String}.to_json
    routes = {
      {"GET", "/", service},
      {"GET", "/health", service},
      {"GET", "/v1/info", service},
      {"GET", "/v1/public/stats", %({"status":"ok","stats":{"posts":{"total":0,"published":0}}})},
      {"POST", "/v1/auth", %({"status":"ok","service":"marble-server","action":"attempt"})},
      {"DELETE", "/v1/auth", %({"status":"ok","service":"marble-server","action":"destroy"})},
    }
    routes.each do |method, path, expected|
      result = HTTP::Client.exec(method, "http://#{address}#{path}")
      result.status_code.should eq(200)
      result.headers["Content-Type"].should eq("application/json")
      result.body.should eq(expected)
    end
  ensure
    server.try &.close
    Kemal.config.clear
  end
end
