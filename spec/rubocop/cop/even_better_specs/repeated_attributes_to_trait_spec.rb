# frozen_string_literal: true

RSpec.describe RuboCop::Cop::EvenBetterSpecs::RepeatedAttributesToTrait do
  it "flags each occurrence of a literal attribute passed to the same factory Min times" do
    source = <<~RUBY
      describe Company do
        it 'is in New York' do
          company = create(:company, time_zone: 'America/New_York')

          expect(company.time_zone).to eq('America/New_York')
        end

        it 'builds in New York' do
          company = FactoryBot.build(:company, name: 'Acme', time_zone: "America/New_York")

          expect(company).to be_valid
        end

        it 'lists New York companies' do
          create_list(:company, 2, time_zone: 'America/New_York')

          expect(described_class.count).to eq(2)
        end
      end
    RUBY

    expect(offenses(source)).to eq(["EvenBetterSpecs/RepeatedAttributesToTrait"] * 3)
  end

  it "says which attribute and factory to turn into a trait" do
    source = <<~RUBY
      describe ShopifyStore do
        it 'is connected' do
          store = create(:shopify_store, credentials: {"access_token" => "shpat_permanent"})

          expect(store).to be_connected
        end

        it 'is active' do
          store = create(:shopify_store, credentials: {"access_token" => "shpat_permanent"})

          expect(store).to be_active
        end

        it 'is syncable' do
          store = build(:shopify_store, credentials: {"access_token" => "shpat_permanent"})

          expect(store).to be_syncable
        end
      end
    RUBY

    expect(offenses(source, field: "message").last).to eq(
      '`credentials: {"access_token" => "shpat_permanent"}` is passed to `:shopify_store` 3 times in this file: ' \
      "make it a trait, e.g. `build(:shopify_store, :<name>)`."
    )
  end

  it "does not count non-literal values, other factories or attributes below Min" do
    source = <<~RUBY
      describe Company do
        it 'is in New York' do
          company = create(:company, time_zone: 'America/New_York', created_at: Time.current)
          create(:company, time_zone: 'America/New_York', created_at: Time.current)
          create(:store, time_zone: 'America/New_York', company: company)
          create(:store, company: company)
          create(:store, company: company)

          expect(company.time_zone).to eq('America/New_York')
        end
      end
    RUBY

    expect(offenses(source)).not_to include("EvenBetterSpecs/RepeatedAttributesToTrait")
  end

  it "does not count calls to other methods" do
    source = <<~RUBY
      describe Company do
        it 'is in New York' do
          company = create(:company)

          company.update(time_zone: 'America/New_York')
          company.update(time_zone: 'America/New_York')
          company.update(time_zone: 'America/New_York')

          expect(company.time_zone).to eq('America/New_York')
        end
      end
    RUBY

    expect(offenses(source)).not_to include("EvenBetterSpecs/RepeatedAttributesToTrait")
  end
end
