require "open-uri"
require "json"

class GamesController < ApplicationController
  def new
    vowels = %w[A E I O U]
    consonants = ("A".."Z").to_a - vowels

    session[:score_total] ||= 0

    vowel_letters = Array.new(3) { vowels.sample }
    consonant_letters = Array.new(7) { consonants.sample }

    @letters = (vowel_letters + consonant_letters).shuffle
  end

  def score
    @word = params[:word]
    @letters = params[:letters].split

    session[:score_total] ||= 0

    if !included?(@word, @letters)
      @points = 0
      @message = "Sorry but #{@word} can't be built out of #{@letters.join(', ')}"
    elsif !english_word?(@word)
      @points = 0
      @message = "Sorry but #{@word} is not a valid English word."
    else
      @points = @word.length
      session[:score_total] += @points
      @message = "Congratulations! #{@word} is valid! (+#{@points} points)"
    end

    @total_score = session[:score_total]
  end

  def reset
    session[:score_total] = 0
    redirect_to new_path
  end

  private

  def included?(word, letters)
    word.upcase.chars.all? do |char|
      word.upcase.count(char) <= letters.count(char)
    end
  end

  def english_word?(word)
    url = "https://dictionary.lewagon.com/#{word}"
    response = URI.open(url).read
    data = JSON.parse(response)
    data["found"]
  end
end
