# frozen_string_literal: true

class BaseService
  def self.perform(**kargs)
    new(**kargs).perform
  end
end
