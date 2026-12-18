Clone the repository :
- Using SSH : `git clone git@github.com:MSU-Libraries/vufind-docker.git`
- Using HTTPS : `git clone https://github.com/MSU-Libraries/vufind-docker.git`

Build the image : `docker build -t vufind-docker .`

Start the container : `docker compose up -d`

Vufind is available at http://localhost/vufind/ on the host machine

To connect to the VNC server and watch the integration tests (only when HEADLESS_BROWSER=0 and VNC_SERVER=1)
use a VNC client to connect to `localhost` port is `5900` which is the default and shouldn't be necessary.

To connect to the container `docker exec -it $(docker ps -f NAME=vufind-docker -q) bash` (if you built the container using `vufind-docker` for name)

Running all the tests : `/mnt/scripts/phing.sh phpunit`

Running only tests for a file (or a directory) :
`/mnt/scripts/phing.sh phpunit -Dphpunit_extra_params=${VUFIND_HOME}/module/VuFind/tests/unit-tests/src/VuFindTest/GetThisLoaderTest.php`