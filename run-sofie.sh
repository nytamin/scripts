# Run Sofie Core and a Playout Gateway locally, in Docker

# Pull images

docker pull mongo:6.0
docker pull sofietv/tv-automation-server-core:release53
docker pull sofietv/tv-automation-playout-gateway:release53
docker pull ghcr.io/superflytv/sofie-automation-rundown-editor:latest

# Reset

docker stop mongo
docker stop sofie-core
docker stop sofie-pgw

docker rm mongo
docker rm sofie-core
docker rm sofie-pgw

#

docker network create -d bridge sofie

docker volume create db-data
docker volume create sofie-store
docker volume create rde-data

# Run Docker containers


docker run --name mongo --restart always -p 27017:27017 -v db-data:/data/db --network sofie -d mongo:6.0 --replSet rs0 --bind_ip_all
docker exec mongo mongosh --quiet --eval "try {rs.initiate()} catch(e) {rs.status().ok}"

docker run --name sofie-core --restart always -p 3000:3000 -p 3005:3005 -e PORT=3000 -e MONGO_URL="mongodb://mongo:27017/meteor" -e MONGO_OPLOG_URL="mongodb://mongo:27017/local" -e ROOT_URL="http://localhost:3000" -e SOFIE_STORE_PATH="/mnt/sofie-store" -v sofie-store:/mnt/sofie-store --network sofie -d sofietv/tv-automation-server-core:release53
docker run --name sofie-pgw --restart always -e DEVICE_ID=playoutGateway0 -e CORE_HOST=sofie-core -e CORE_PORT=3000 --network sofie -d sofietv/tv-automation-playout-gateway:release53

docker run --name sofie-rde --restart always -e PORT=3010 -p 3010:3010 --network sofie -v rde-data:/app/data -d ghcr.io/superflytv/sofie-automation-rundown-editor:latest
