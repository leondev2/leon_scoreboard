# leon_scoreboard

A simple and clean scoreboard for FiveM ESX servers.

## Features
- Shows online players count
- Displays staff members with Discord avatars
- Activity reward system (gives money for playing)
- Clean UI design

## Installation
1. Download this resource
2. Put it in your `resources` folder
3. Add `ensure leon_scoreboard` to your `server.cfg`
4. Configure the settings in `config.lua`
5. **Important**: Set your Discord bot token in `server/main.lua` (line 3)

## Configuration
All settings can be changed in `config.lua`:
- `DefaultAvatar`: Default avatar if Discord can't be reached
- `StaffGroups`: List of staff groups to show on scoreboard
- `ActivityRewardSeconds`: Time in seconds for activity reward
- `ActivityRewardBank`: Amount of money to give as reward

## Discord Bot Setup
To get Discord avatars working, you need to:
1. Go to https://discord.com/developers/applications
2. Create a new application
3. Go to "Bot" section and create a bot
4. Copy the bot token
5. Paste it in `server/main.lua` at line 3

## Screenshots
![Scoreboard Open](https://cdn.discordapp.com/attachments/1146364137119690792/1522201623743430716/image.png?ex=6a479c3c&is=6a464abc&hm=836f1651d310a780e262ed5b3c05404ac4e63d286ec23ca8eb0ef6cbc42de91b&)
![Scoreboard Closed](https://cdn.discordapp.com/attachments/1146364137119690792/1522201624058265710/image.png?ex=6a479c3c&is=6a464abc&hm=4b629cc6f8c9c4b02e99fb07eae973458d03e777d81086853043f946974bbaa7&)

## Usage
- Press `F10` to open the scoreboard

## Requirements
- ESX Legacy
- FiveM server
