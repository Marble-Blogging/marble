require "json"
require "./request_handler"

module Marble::Core::HTTP::JsonHandler
  include RequestHandler

  def handle(ctx : Context) : String
    ctx.response.content_type = "application/json"
    response(ctx).to_json
  end

  abstract def response(ctx : Context)
end
