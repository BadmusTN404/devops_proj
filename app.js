const express = require('express');
const app = express();

app.get ('/', (req, res) => {
  res.send('Badmus has joined the server, so it is up and running');
});

app.listen(3000, () => {
  console.log('The available Server is running on port 3000');
});