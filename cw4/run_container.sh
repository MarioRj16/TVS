docker build -t tvsapp .
docker run -d -p 12001:8014 --name tvsapp1 tvsapp
docker run -d -p 12002:8014 --name tvsapp2 tvsapp
docker run -d -p 12003:8014 --name tvsapp3 tvsapp
docker run -d -p 12004:8014 --name tvsapp4 tvsapp
