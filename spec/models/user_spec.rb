require "rails_helper"

RSpec.describe User, type: :model do
  it "名前・メールアドレス・パスワードがあれば有効であること" do
    user = build(:user)
    expect(user).to be_valid
  end

  describe "名前" do
    it "空だと無効であること" do
      user = build(:user, name: "")
      expect(user).to be_invalid
      expect(user.errors[:name]).to include("を入力してください")
    end

    it "51文字以上だと無効であること" do
      user = build(:user, name: "あ" * 51)
      expect(user).to be_invalid
      expect(user.errors[:name]).to include("は50文字以内で入力してください")
    end
  end

  describe "メールアドレス" do
    it "空だと無効であること" do
      user = build(:user, email: "")
      expect(user).to be_invalid
      expect(user.errors[:email]).to include("を入力してください")
    end

    it "すでに登録されているメールアドレスだと無効であること" do
      create(:user, email: "test@example.com")
      user = build(:user, email: "test@example.com")
      expect(user).to be_invalid
      expect(user.errors[:email]).to include("はすでに存在します")
    end

    it "メールアドレスの形式でないと無効であること" do
      user = build(:user, email: "test.example.com")
      expect(user).to be_invalid
      expect(user.errors[:email]).to include("は不正な値です")
    end

    it "大文字は小文字に、前後の空白は取り除いて保存されること" do
      user = create(:user, email: "  TEST@Example.com  ")
      expect(user.email).to eq("test@example.com")
    end
  end

  describe "パスワード" do
    it "空だと無効であること" do
      user = build(:user, password: "")
      expect(user).to be_invalid
      expect(user.errors[:password]).to include("を入力してください")
    end

    it "7文字以下だと無効であること" do
      user = build(:user, password: "a" * 7)
      expect(user).to be_invalid
      expect(user.errors[:password]).to include("は8文字以上で入力してください")
    end

    it "パスワードはそのままではなく、暗号化して保存されること" do
      user = create(:user, password: "password")
      expect(user.password_digest).to be_present
      expect(user.password_digest).not_to eq("password")
    end
  end
end
