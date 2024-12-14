FROM node:alpine

WORKDIR /home/node/app

COPY package.json .

RUN npm install

COPY tvsapp.js .
COPY files ./files

RUN chown -R node:node /home/node

USER node

ENV NODE_PORT=8014

EXPOSE $NODE_PORT

CMD ["npm", "start"]