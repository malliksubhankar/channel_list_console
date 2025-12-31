class Program
  attr_reader :channel, :title, :start_time, :end_time

  def initialize(channel:, title:, start_time:, end_time:)
    @channel = channel
    @title = title
    @start_time = start_time
    @end_time = end_time
  end

  def to_h
    {
      channel: channel,
      title: title,
      start_time: start_time,
      end_time: end_time
    }
  end
end

require 'httparty'
require 'json'
require 'time'

class TvGuideScraper
  @@programs = []
  def fetch_page(url)
    response = HTTParty.get(url)
  end
  def valid_date?(date_str)
   Date.strptime(date_str, "%Y-%m-%d")
   true
  rescue ArgumentError
   false
  end
  def set_date(year,month,date)
    @full_date = "#{year}-#{month}-#{date}"
    if valid_date?(@full_date)
      @final_date = Time.parse(@full_date).to_date
      true
    else
      false
    end
  end
  def scrape
    (20875..23999).each do |id|
    url = "https://prod95-cdn.dr-massive.com/api/schedules?channels=#{id}&date=#{@final_date}&duration=24&hour=0"
    puts url
    document = fetch_page(url)
    next unless document&.success?
    sc_data = document.parsed_response[0]["schedules"]
    sc_data.each do |data|
     @@programs << Program.new(
        channel: data["item"]["broadcastChannel"]&.strip,
        title: data["item"]["title"]&.strip,
        start_time: data["startTimeInDefaultTimeZone"]&.strip,
        end_time: data["endTimeInDefaultTimeZone"]&.strip
      )
    end
    sleep 0.01
    end
    @@programs
  end

  def export_to_json(programs, file_name = "output_channel_list.json")
    File.open(file_name, "w") do |file|
      file.write(JSON.pretty_generate(programs.map(&:to_h)))
    end
  end
end

scraper = TvGuideScraper.new
puts "Please Enter year:"
year = gets.chomp.strip.to_i
puts "Please Enter month (in numeric value):"
month = gets.chomp.strip.to_i
puts "Please Enter date:"
date = gets.chomp.strip.to_i
if scraper.set_date(year,month,date)
  programs = scraper.scrape
  scraper.export_to_json(programs)
  puts "\nData exported to output_channel_list.json"
else
  puts "Please Enter valid Date!"
end
