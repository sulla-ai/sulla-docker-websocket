FROM node:20-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install ws express

COPY server.js .
COPY www ./www
EXPOSE 8080

CMD ["node", "server.js"]