const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, ScanCommand } = require('@aws-sdk/lib-dynamodb');

const db = DynamoDBDocumentClient.from(new DynamoDBClient({}));

const PREFIX_BY_PATH = {
  '/clubs': 'CLUB#',
  '/eventos': 'EVENTO#',
};

const json = (statusCode, body) => ({
  statusCode,
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify(body),
});

exports.handler = async (event) => {
  const prefix = PREFIX_BY_PATH[event.rawPath];
  if (!prefix) return json(404, { message: 'Ruta no encontrada' });

  try {
    const items = [];
    let ExclusiveStartKey;
    do {
      const page = await db.send(new ScanCommand({
        TableName: process.env.TABLE_NAME,
        FilterExpression: 'begins_with(PK, :p)',
        ExpressionAttributeValues: { ':p': prefix },
        ExclusiveStartKey,
      }));
      items.push(...page.Items);
      ExclusiveStartKey = page.LastEvaluatedKey;
    } while (ExclusiveStartKey);

    const clean = items.map(({ PK, SK, ...rest }) => ({ id: PK.slice(prefix.length), ...rest }));
    if (prefix === 'EVENTO#') clean.sort((a, b) => String(a.fecha).localeCompare(String(b.fecha)));
    else clean.sort((a, b) => String(a.nombre).localeCompare(String(b.nombre), 'es'));

    return json(200, clean);
  } catch (error) {
    console.error(error);
    return json(500, { message: 'Error leyendo DynamoDB' });
  }
};
