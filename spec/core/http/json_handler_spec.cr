require "../../spec_helper"
require "../../../src/core/http/json_handler"

private class EchoHandler
  include Marble::Core::HTTP::JsonHandler

  def response(ctx : Context)
    name = ctx.request.headers["X-Name"]? || raise ArgumentError.new("missing name")
    {name: name}
  end
end

describe Marble::Core::HTTP::JsonHandler do
  it "passes the request through and serializes the payload once without changing the status" do
    request = HTTP::Request.new("GET", "/", HTTP::Headers{"X-Name" => "a\"b"})
    response = HTTP::Server::Response.new(IO::Memory.new)
    response.status_code = 201
    ctx = HTTP::Server::Context.new(request, response)

    body = EchoHandler.new.handle(ctx)

    JSON.parse(body)["name"].as_s.should eq("a\"b")
    response.headers["Content-Type"].should eq("application/json")
    response.status_code.should eq(201)
  end

  it "propagates handler errors" do
    request = HTTP::Request.new("GET", "/")
    ctx = HTTP::Server::Context.new(request, HTTP::Server::Response.new(IO::Memory.new))

    expect_raises(ArgumentError, "missing name") { EchoHandler.new.handle(ctx) }
  end
end
