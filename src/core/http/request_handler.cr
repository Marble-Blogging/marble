require "http/server"

module Marble::Core::HTTP::RequestHandler
  private alias Context = ::HTTP::Server::Context

  abstract def handle(ctx : Context)
end
