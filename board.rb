class Board
  attr_accessor :player1_stats, :player2_stats, :round_ended, :total_game

  def initialize()
    @board = Array.new(3) { Array.new(3, ' ') }
    @player1_stats = 0
    @player2_stats = 0
    @total_game = 0
    @move_existed = []
    @round_ended = false
  end

  def show
    rows = @board.map { |row| " " + row.join(' | ') + " \n" }
    joiner = Array.new(3, '---').join('+') + "\n"
    rows.join(joiner)
  end

  def show_stats
    puts "\n
    -----------Game Stats------------
    Up to now, #{@total_game} game(s) are played. 
    Player 1 won #{@player1_stats} rounds.
    Player 2 won #{@player2_stats} rounds. 
    Player 1's winning rate: #{@player1_stats / @total_game.to_f * 100}%
    Player 2's winning rate: #{@player2_stats / @total_game.to_f * 100}%
    ---------------------------------\n\n"
  end

  def show_game
    puts "\n\n---------------------------\n----------Game ##{@total_game}----------\n---------------------------"
  end

  def show_round(round)
    puts "\n----------\nRound\##{round}: #{round.odd?? "Player 1" : "Player 2"}"
  end

  def play(round)
    move = self.call_for_move
    @board[move[0] - 1][move[1] - 1] = "#{round.odd?? 'x': 'o'}"
  end

  def judge(round)
    if check_row(round) || check_col(round) || check_diag(round)
      if round.odd?
        @player1_stats += 1
        @board = Array.new(3) { Array.new(3, ' ') }
        @move_existed = []
        @round_ended = true
        puts 'Player1 wins'
      else 
        @player2_stats += 1
        @board = Array.new(3) { Array.new(3, ' ') }
        @move_existed = []
        @round_ended = true
        puts 'Player2 wins'
      end
    end
    if round == 9
      @board = Array.new(3) { Array.new(3, ' ') }
      @move_existed = []
      @round_ended = true
      puts 'It is a draw'
    end
  end

  def call_for_move
    puts 'Please enter your move, with row first and col second. (Ex. \'1,3\')'
    while true do
      move = gets.strip.delete(' ')
      move = [move[0].to_i, move[2].to_i]
      if move.length == 2 && [1, 2, 3].include?(move[0]) && [1, 2, 3].include?(move[1]) && !(@move_existed.include?(move))
        @move_existed.append(move)
        return move
      end
      puts 'Please enter a valid move'
    end
  end

  def check_row(round)
    @board.any? { |row| row.all? { |piece| piece == (round.odd?? 'x' : 'o') } }
  end

  def check_col(round)
    for i in 0..3
      if [@board[0][i], @board[1][i], @board[2][i]].all? { |piece| piece == (round.odd?? 'x' : 'o') }
        return true
      end
    end
    return false
  end

  def check_diag(round)
    if [@board[0][0], @board[1][1], @board[2][2]].all? { |piece| piece == (round.odd?? 'x' : 'o') }
        return true
    elsif [@board[0][2], @board[1][1], @board[2][0]].all? { |piece| piece == (round.odd?? 'x' : 'o') }
        return true
    end
    return false
  end
end