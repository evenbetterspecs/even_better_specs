# frozen_string_literal: true

RSpec.describe RuboCop::Cop::EvenBetterSpecs::FactoryOverCreate do
  it "flags records created from a model constant" do
    source = <<~RUBY
      describe Policy do
        it 'creates a transaction' do
          Product.create(name: 'Shirt')
          Product.create!(name: 'Shirt')
          Billing::Invoice.create!(amount: 10)
          Product.new(name: 'Shirt').save
          Product.new(name: 'Shirt').save!
          Product.find_or_create_by!(name: 'Shirt')

          expect(Product.count).to eq(1)
        end
      end
    RUBY

    expect(offenses(source)).to eq(["EvenBetterSpecs/FactoryOverCreate"] * 6)
  end

  it "suggests the factory named after the last constant segment" do
    source = <<~RUBY
      describe Policy do
        it 'records the transaction' do
          policy = create(:policy)

          TransactionRecord.create!(user_id: policy.company.owner.id, company_id: policy.company.id, transactionable: policy)
          Billing::HTTPInvoice.new(amount: 10).save!

          expect(policy.transaction_records.count).to eq(1)
        end
      end
    RUBY

    expect(offenses(source, field: "message")).to eq(
      [
        "Use a factory (`create(:transaction_record, ...)`) instead of `TransactionRecord.create!`.",
        "Use a factory (`create(:http_invoice, ...)`) instead of `Billing::HTTPInvoice.new.save!`."
      ]
    )
  end

  it "does not flag factories, the code under test, allowed namespaces or calls without a model receiver" do
    source = <<~RUBY
      describe Policy do
        it 'creates a policy' do
          create(:product)
          FactoryBot.create(:product)
          described_class.create(name: 'Basic')
          subject.create
          create_policy(name: 'Basic')
          Product.new(name: 'Shirt')
          Tempfile.create('policy')
          Stripe::Customer.create(email: 'buyer@example.com')
          BCrypt::Password.create('made-up')

          expect(Policy.count).to eq(1)
        end
      end
    RUBY

    expect(offenses(source)).not_to include("EvenBetterSpecs/FactoryOverCreate")
  end

  it "does not flag the described class, whose validations are under test" do
    source = <<~RUBY
      RSpec.describe Billing::Invoice do
        describe '.create!' do
          it 'requires an amount' do
            expect { Billing::Invoice.create!(amount: nil) }.to raise_error(ActiveRecord::RecordInvalid)
          end
        end
      end
    RUBY

    expect(offenses(source)).not_to include("EvenBetterSpecs/FactoryOverCreate")
  end
end
