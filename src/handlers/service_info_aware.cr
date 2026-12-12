require "../core/structs/service_info"

module Marble::Handlers::ServiceInfoAware
  private alias ServiceInfo = Marble::Core::Structs::ServiceInfo

  def initialize(@service_info : ServiceInfo)
  end
end
