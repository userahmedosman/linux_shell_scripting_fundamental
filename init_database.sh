#!/bin/bash

#kill any mysql active container(if any)

container_id=$(sudo docker container ls --filter "ancestor=mysql" -q)
if ! [[ -z $container_id ]]; then
    echo "Existing running mysql container found and being deleted.."
    sudo docker rm $container_id -f
fi

#pull and run the mysql container
sudo docker run --rm --name mydb -h mydb -e MYSQL_ROOT_PASSWORD=P@ssw0rd -d mysql:latest && echo "Mysql container is running"

for (( attempt = 1; attempt <= 9; attempt++ )) do 
    if sudo docker exec -it mydb mysql -uroot -pP@ssw0rd -e "SELECT 1;" &> /dev/null; then
        echo "mysql database connection successful"
        break
    else 
        echo "connection failed! attempting another reconnection  $attempt/9.."
        sleep 60
    fi

done

# create mysql database and table
sudo docker exec -i mydb mysql -w -uroot -pP@ssw0rd -e 'CREATE DATABASE namesdb; USE namesdb; CREATE TABLE passwd (name VARCHAR(20), uid INT, gid INT, comments VARCHAR(30), home_dir VARCHAR(30), default_shells VARCHAR(30))'
# Read  /etc/passwd and extract user information
# Use the cut command to extract the corrosponding field and create arrays
pwd=/etc/passwd
_usernames=$(cut -d: -f1 $pwd)
_uids=$(cut -d: -f3 $pwd)
_gids=$(cut -d: -f4 $pwd)
_comments=$(cut -d: -f5 $pwd)
_home_dirs=$(cut -d: -f6 $pwd)
_default_shells=$(cut -d: -f7 $pwd)


# We will need to rebuild the arrays as the cut command does't put it in a proper format
declare -a usernames uids gids comments home_dirs default_shells

n=0
for name in $_usernames
do 
    usernames[n]=$name
    ((n++))
done

n=0
for uid in $_uids
do 
    uids[n]=$uid
    ((n++))
done

n=0
for gid in $_gids
do 
    gids[n]=$gid
    ((n++))
done

n=0
for comment in $_comments
do 
    comments[n]=$comment
    ((n++))
done

n=0
for home_dir in $_home_dirs
do 
    home_dirs[n]=$home_dir
    ((n++))
done

n=0
for default_shell in $_default_shells
do 
    default_shells[n]=$default_shell
    ((n++))
done

for ((i=0; i<$n; i++))
do
    sudo docker exec mydb mysql -w -uroot -pP@ssw0rd -e "USE namesdb; INSERT INTO passwd VALUES('${usernames[i]}', '${uids[i]}', '${gids[i]}', '${comments}', '${home_dirs}', '${default_shells}')" 2> /dev/null
done
echo "Data loaded to database successfully !"