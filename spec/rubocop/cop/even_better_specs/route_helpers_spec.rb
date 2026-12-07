# frozen_string_literal: true

RSpec.describe RuboCop::Cop::EvenBetterSpecs::RouteHelpers do
  it "flags string and interpolated string paths in request specs" do
    source = <<~'RUBY'
      describe UsersController, type: :request do
        it 'manages users' do
          get '/users'
          post "/users/#{user.id}/activate", params: { active: true }
          put('/users/1')
          patch "#{users_base}/1"
          delete '/users/1'
          head '/users'

          expect(response).to have_http_status(:ok)
        end
      end
    RUBY

    expect(offenses(source)).to eq(["EvenBetterSpecs/RouteHelpers"] * 6)
  end

  it "flags specs under spec/requests without type metadata" do
    source = <<~RUBY
      describe UsersController do
        it 'lists users' do
          get '/users'

          expect(response).to have_http_status(:ok)
        end
      end
    RUBY

    expect(offenses(source, path: "spec/requests/users_spec.rb")).to eq(["EvenBetterSpecs/RouteHelpers"])
  end

  it "accepts route helpers, variables and calls with a receiver" do
    source = <<~RUBY
      describe UsersController, type: :request do
        it 'lists users' do
          path = users_path
          get users_path
          get path
          client.get '/users'

          expect(response).to have_http_status(:ok)
        end
      end
    RUBY

    expect(offenses(source)).to eq([])
  end

  it "skips routes drawn inside the spec" do
    source = <<~RUBY
      describe UsersController, type: :request do
        it 'raises not found' do
          Rails.application.routes.draw do
            post 'test_controller' => 'test#index'
            get '/test', to: 'test#show'
          end
          with_routing do |set|
            set.draw { get '/other', to: 'test#other' }
          end

          expect(response).to have_http_status(:not_found)
        end
      end
    RUBY

    expect(offenses(source)).to eq([])
  end

  it "skips rswag operations" do
    source = <<~RUBY
      describe 'Users API', type: :request do
        path '/users' do
          get('List users') do
            response(200, 'ok') do
              run_test!
            end
          end
        end
      end
    RUBY

    expect(offenses(source)).not_to include("EvenBetterSpecs/RouteHelpers")
  end

  it "ignores specs that are not request specs" do
    source = <<~RUBY
      describe User do
        it 'fetches the user' do
          get '/users/1'

          expect(response).to be_successful
        end
      end
    RUBY

    expect(offenses(source)).to eq([])
  end
end
