var express = require('express');
var app = express();

app.use(express.json());

var routes = require('./routes/legacy-routes');
app.use('/api', routes);

var PORT = process.env.PORT || 3000;

if (require.main === module) {
  app.listen(PORT, function () {
    console.log('Server running on port ' + PORT);
  });
}

module.exports = app;
