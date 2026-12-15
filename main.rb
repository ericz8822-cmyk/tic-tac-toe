require_relative 'board'

board = Board.new

puts "
Hello. 
You are now playing game tic-tac-toe. 
The first player will use the mark \'x\';
and the second player will use the mark \'o\'.
Have fun!"

while true do
  board.total_game += 1
  board.show_game
  round = 0
  until board.round_ended
    round += 1
    board.show_round(round)
    board.play(round)
    puts board.show
    board.judge(round)
  end
  board.round_ended = false
  board.show_stats
  puts 'Do you want to continue playing the game y/n'
  ans = gets.strip
  if ans == 'n'
    break
  end
end