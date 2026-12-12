require "../../../core/http/json_handler"
require "../../service_info_aware"

module Marble::Handlers::V1::Auth
  class Attempt
    include Marble::Core::HTTP::JsonHandler
    include Marble::Handlers::ServiceInfoAware

    def response(ctx : Context)
      {
        status:  "ok",
        service: @service_info.service,
        action:  "attempt",
      }
    end
  end
end
