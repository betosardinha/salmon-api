module V1
  class UserSerializer < Base::RecordSerializer
    attributes :id, :name

    def id
      object.public_id
    end

    def type
      "user"
    end
  end
end
