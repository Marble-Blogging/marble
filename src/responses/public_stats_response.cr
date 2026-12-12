require "json"

module Marble::Responses
  record PublicStatsResponse do
    def status : String
      "ok"
    end

    def to_json(json : JSON::Builder) : Nil
      {
        status: status,
        stats:  {
          posts: {
            total:     0,
            published: 0,
          },
        },
      }.to_json(json)
    end
  end
end
