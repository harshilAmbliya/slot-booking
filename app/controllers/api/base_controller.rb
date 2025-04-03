module Api
  class BaseController < ApplicationController
    include JwtAuthentication
    # Base controller for API endpoints
  end
end 