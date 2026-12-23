require 'json'

begin
  response = JSON.parse($stdin.read)
rescue JSON::ParserError
  response = nil
end
puts response[ARGV.first] if response.is_a?(Hash)
