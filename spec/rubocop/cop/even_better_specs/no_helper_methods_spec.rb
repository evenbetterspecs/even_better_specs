# frozen_string_literal: true

RSpec.describe RuboCop::Cop::EvenBetterSpecs::NoHelperMethods do
  it "flags calls from examples to methods defined in the spec file" do
    source = <<~RUBY
      describe User do
        def build_user(name)
          build(:user, name: name)
        end

        def self.admin
          :admin
        end

        it 'returns the name' do
          user = build_user('Edson')

          expect(user.name).to eq('Edson')
        end

        it 'is not an admin' do
          expect(build_user('Edson').role).not_to eq(admin)
        end
      end
    RUBY

    expect(offenses(source)).to eq(["EvenBetterSpecs/NoHelperMethods"] * 3)
  end

  it "does not flag methods defined elsewhere or calls outside examples" do
    source = <<~RUBY
      describe User do
        def build_user
          build(:user)
        end

        it 'builds a user' do
          user = build(:user)

          expect(user.name).to eq('Edson')
        end
      end
    RUBY

    expect(offenses(source)).to eq([])
  end

  it "allows methods from support helpers that the spec file does not define" do
    source = <<~RUBY
      describe User do
        it 'signs in' do
          user = build(:user)

          sign_in_as(user)

          expect(user).to be_signed_in
        end
      end
    RUBY

    expect(offenses(source)).to eq([])
  end

  it "flags calls in nested contexts, specify and one-line examples" do
    source = <<~RUBY
      describe User do
        def build_user
          build(:user)
        end

        context 'when admin' do
          it 'is valid' do
            expect(build_user).to be_valid
          end
        end

        specify { expect(build_user).to be_valid }
      end
    RUBY

    expect(offenses(source)).to eq(["EvenBetterSpecs/NoHelperMethods"] * 2)
  end

  it "allows calls with a receiver, local variables and calls between helpers" do
    source = <<~RUBY
      describe User do
        def full_name
          'Edson'
        end

        def build_user
          build(:user, name: full_name)
        end

        it 'returns the full name' do
          full_name = 'Edson'
          user = build(:user)

          expect(user.full_name).to eq(full_name)
        end
      end
    RUBY

    expect(offenses(source)).to eq([])
  end

  it "does not flag helper calls outside examples" do
    source = <<~RUBY
      describe User do
        def sign_in_admin
          sign_in(:admin)
        end

        before { sign_in_admin }
      end
    RUBY

    expect(offenses(source)).not_to include("EvenBetterSpecs/NoHelperMethods")
  end
end
