require "json"

ActiveSupport::Notifications.subscribe("process_action.action_controller") do |*args|
  event = ActiveSupport::Notifications::Event.new(*args)
  payload = event.payload

  next if payload[:path] == "/metrics"

  log_entry = {
    timestamp: Time.zone.now.iso8601(3),
    level: (payload[:status].to_i >= 500 ? "ERROR" : "INFO"),
    service: "padel-booking-api",
    method: payload[:method],
    path: payload[:path],
    controller: payload[:controller],
    action: payload[:action],
    status: payload[:status],
    duration_ms: event.duration.round(2),
    db_runtime_ms: payload[:db_runtime]&.round(2)
  }

  Rails.logger.info(log_entry.to_json) unless Rails.env.test?
end