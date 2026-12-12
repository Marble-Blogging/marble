require "../core/http/json_handler"
require "./service_info_aware"

module Marble::Handlers
  class Health
    include Marble::Core::HTTP::JsonHandler
    include Marble::Handlers::ServiceInfoAware

    def response(ctx : Context)
      @service_info
    end
  end
end
