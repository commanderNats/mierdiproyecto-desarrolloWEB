#todo esto es para construir la aplicacion en next.js
FROM node:20-alpine 

WORKDIR /app

# copiar los archivos de le package json
COPY package*.json ./

# instalar dependencias
RUN npm install

# Copy the rest of your source code
COPY . .

# copiar el codigo de source ?????
#RUN npm run build


# algo the exponer el puerto de next.js jaja no capte
EXPOSE 3000


# START LE SERVIDORE
CMD ["npm", "run","dev"]