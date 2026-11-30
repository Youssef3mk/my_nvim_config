cd /home/youssef/.config/nvim
 git add .
TIME_VAR=$(date +'%I:%M %p')

git commit -m "up neovim config $TIME_VAR (auto)"
git push origin main


