Rails.application.config.to_prepare do
  ActiveModelSerializers.config.adapter = V1::EnvelopeAdapter
end
