#!/bin/bash
echo "Checking docker availability ..."
sleep 2
if ! command -v docker &> /dev/null; then
    echo "Docker is not installed !"
    read -p "Do you want to install it ? ('y' or 'n'): " i

    until (( "${i,,}" == "y" || "${i,,}" == "n"  )) do 
        read -p "Please enter letter 'y' for yes or letter 'n' for no: " i
    done
    if (( $i == 'n')) ; then
        exit 0
    else
        echo "Starting Docker installation please wait..."
        if ! command -v curl &> /dev/null; then
            echo "Curl was not installed, installing curl first..."
            sudo apt install curl -y
        fi
        curl -fsSL https://get.docker.com -o get-docker.sh
        sudo sh get-docker.sh
        
    fi
    else
    echo "Docker exist on your system"
fi
sleep 2
echo "Cheking if docker is active or dead ..."
if ! command -v systemctl &> /dev/null; then
    sudo install systemctl -y
    else
        if ! systemctl is-active --quiet docker; then
            echo "Docker is dead.."
            echo "Enabling docker service..."
            sudo systemctl start docker
            sudo systemctl enable docker

        else
            sleep 2
            echo "Docker is active and already runnig !"
        fi
fi