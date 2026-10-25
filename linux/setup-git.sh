#!/bin/bash
set -e
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'
echo -e "${BLUE}===> AUTOMATED GIT & SSH KEY SETUP FOR ZORIN OS <===${NC}\n"
read -p "Enter your Name (for Git config): " GIT_NAME
read -p "Enter your Email (for Git & SSH key): " GIT_EMAIL
if [ -z "$GIT_NAME" ] || [ -z "$GIT_EMAIL" ]; then
    echo -e "${YELLOW}Warning: Name or Email cannot be empty! Aborting.${NC}"
    exit 1
fi
echo -e "\n${BLUE}[1/5] Updating system, installing Git and gnome-text-editor...${NC}"
sudo apt update
sudo apt install -y git gnome-text-editor
echo -e "\n${BLUE}[2/5] Configuring Git global settings...${NC}"
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
git config --global init.defaultBranch main
git config --global core.editor "gnome-text-editor --wait"
echo -e "\n${BLUE}[3/5] Generating SSH key (Ed25519)...${NC}"
mkdir -p ~/.ssh
chmod 700 ~/.ssh
SSH_KEY_PATH="$HOME/.ssh/id_ed25519"
if [ -f "$SSH_KEY_PATH" ]; then
    echo -e "${YELLOW}Existing SSH key detected at $SSH_KEY_PATH. Skipping generation.${NC}"
else
    ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$SSH_KEY_PATH" -N ""
fi
echo -e "\n${BLUE}[4/5] Adding SSH key to ssh-agent...${NC}"
eval "$(ssh-agent -s)"
ssh-add "$SSH_KEY_PATH"
echo -e "\n${BLUE}[5/5] Setup completed!${NC}"
echo -e "${GREEN}====================================================================${NC}"
echo -e "${GREEN}  GIT AND SSH KEY SETUP SUCCESSFUL!${NC}"
echo -e "${GREEN}====================================================================${NC}\n"
echo -e "Here is your ${YELLOW}PUBLIC KEY${NC} (Copy the text below):"
echo -e "${GREEN}--------------------------------------------------------------------${NC}"
cat "${SSH_KEY_PATH}.pub"
echo -e "${GREEN}--------------------------------------------------------------------${NC}\n"
echo -e "Add this key to your account:"
echo -e "   - GitHub: https://github.com/settings/ssh/new"
echo -e "   - GitLab: https://gitlab.com/-/profile/keys"
