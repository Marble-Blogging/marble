require "json"
require "../../marble"

module Marble::Core::Structs
  record ServiceInfo, service : String do
    def status : String
      "ok"
    end

    def version : String
      Marble::VERSION
    end

    def dependencies : Hash(String, String)
      {} of String => String
    end

    def to_json(json : JSON::Builder) : Nil
      {
        status:       status,
        service:      service,
        version:      version,
        dependencies: dependencies,
      }.to_json(json)
    end
  end
end
