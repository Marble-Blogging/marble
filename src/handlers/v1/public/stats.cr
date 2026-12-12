require "../../../config/root"
require "../../../core/http/json_handler"
require "../../../responses/public_stats_response"

module Marble::Handlers::V1::Public
  class Stats
    include Marble::Core::HTTP::JsonHandler

    private alias PublicStatsResponse = Marble::Responses::PublicStatsResponse

    def initialize(@config : Marble::Config::Root)
    end

    def response(ctx : Context)
      PublicStatsResponse.new
    end
  end
end
