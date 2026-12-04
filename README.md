# SEA · Web pública (hackathon AWS)

La cara pública de SEA: los clubs, los próximos eventos y cómo unirse.

## Qué hay aquí

```text
frontend-ventana/    Web 2 "La ventana" (la principal)
  index.html         La página
  datos.js           Clubs y eventos. EDITA ESTO con los datos reales
  config.js          Lo rellena solo el script de despliegue
frontend/            Web 1 "Manifiesto" (alternativa, sin datos dinámicos)
backend/
  template.yaml      Toda la infraestructura de AWS
  src/app.js         La API: GET /clubs y GET /eventos
scripts/
  desplegar.sh       Sube todo a AWS con un comando
  cargar-datos.sh    Copia datos.js a la base de datos
```

Cómo funciona: el visitante abre la web (CloudFront → S3), la web pide los clubs y los eventos a la API (API Gateway → Lambda → DynamoDB) y los pinta. Si la API no responde, la web enseña los datos de `datos.js`, así que nunca sale vacía. Abajo a la derecha, el pie de página dice de dónde vienen los datos.

---

## Despliegue paso a paso

Todo se hace en la **Terminal**. En Cursor: menú *Terminal → New Terminal*. Debe abrirse ya dentro de la carpeta `Web SEA`. Si no, escribe:

```bash
cd "/Users/alvarosangil/00_Proyectos/Hackathon/Web SEA"
```

Copia cada comando, pégalo en la Terminal y pulsa Enter. Espera a que termine antes de pasar al siguiente.

### Paso 1. Mira la web en tu ordenador (opcional, 1 minuto)

```bash
cd frontend-ventana && python3 -m http.server 8000
```

Abre http://localhost:8000 en el navegador. Para pararlo, vuelve a la Terminal y pulsa `Ctrl + C`. Después vuelve a la carpeta del proyecto con `cd ..`

### Paso 2. Instala las herramientas de AWS (5 minutos, solo una vez)

```bash
brew install awscli aws-sam-cli
```

Para comprobar que se han instalado, ejecuta esto. Deben salir dos números de versión:

```bash
aws --version && sam --version
```

### Paso 3. Conecta tu ordenador con tu cuenta de AWS (5 minutos, solo una vez)

Necesitas dos claves: **Access key ID** y **Secret access key**.

**Si el hackathon os da las claves** (por ejemplo, en una página con "Command line or programmatic access"), copia las tres líneas `export AWS_...` que te dan, pégalas en la Terminal y salta al paso 4. Ojo: esas claves caducan, y cada Terminal nueva necesita que las pegues otra vez.

**Si tienes tu propia cuenta de AWS con los créditos:**

1. Entra en https://console.aws.amazon.com
2. En el buscador de arriba escribe **IAM** y entra.
3. Menú izquierdo: **Users** → botón **Create user**.
4. Nombre: `hackathon`. Pulsa **Next**.
5. Elige **Attach policies directly**, busca `AdministratorAccess`, márcala, pulsa **Next** y luego **Create user**.
6. Pulsa sobre el usuario `hackathon` → pestaña **Security credentials** → **Create access key**.
7. Elige **Command Line Interface (CLI)**, marca la casilla de confirmación, pulsa **Next** y luego **Create access key**.
8. **No cierres esa pantalla.** Copia las dos claves.

Ahora, en la Terminal:

```bash
aws configure
```

Te hará cuatro preguntas:

| Pregunta | Qué escribir |
|---|---|
| AWS Access Key ID | la primera clave |
| AWS Secret Access Key | la segunda clave |
| Default region name | `eu-west-1` |
| Default output format | `json` |

Comprueba que funciona. Debe salir un número de cuenta de 12 cifras:

```bash
aws sts get-caller-identity
```

Nunca pegues estas claves en ningún archivo del proyecto ni en un chat.

### Paso 4. Pon los datos reales (10 minutos)

Abre `frontend-ventana/datos.js` y cambia los clubs y los eventos de ejemplo por los de verdad. Reglas:

- Cada club y cada evento necesita un `id` distinto: una palabra corta, sin espacios.
- Las fechas van como `2027-01-23` o `2027-01-23T18:30`. Los eventos pasados se ocultan solos.
- Si no tienes enlace, deja `enlace: ""` y no saldrá el botón.

### Paso 5. Despliega (10-15 minutos la primera vez)

```bash
./scripts/desplegar.sh
```

Verás mucho texto. La parte lenta es CloudFront (5-10 minutos); es normal que parezca parado. Al final sale en verde:

```text
Listo. Tu web está en:
    https://dxxxxxxxxxxxx.cloudfront.net
```

**Apunta esa URL: es la que enseñáis en la demo.**

### Paso 6. Carga los clubs y eventos en la base de datos (1 minuto)

```bash
./scripts/cargar-datos.sh
```

### Paso 7. Comprueba que todo va

Abre la URL del paso 5. Abajo del todo, a la derecha, debe poner **"Datos en directo desde AWS"** con un punto verde. Eso significa que la web lee de DynamoDB a través de la API. Si pone "Datos de ejemplo", mira la sección de problemas.

---

## Cambiar cosas después

| Quiero... | Ejecuta |
|---|---|
| Cambiar textos o diseño | Edita `frontend-ventana/index.html` y luego `./scripts/desplegar.sh` |
| Cambiar clubs o eventos | Edita `frontend-ventana/datos.js` y luego `./scripts/cargar-datos.sh` |
| Publicar la web 1 en vez de la 2 | `./scripts/desplegar.sh frontend` |

Truco para la demo: añade un evento en `datos.js`, ejecuta `./scripts/cargar-datos.sh` y recarga la web delante del jurado. Aparece sin volver a desplegar la página.

---

## Si algo falla

**"permission denied" al ejecutar un script**

```bash
chmod +x scripts/*.sh
```

**"AWS no te reconoce"**: repite el paso 3. Si usas claves del hackathon, puede que hayan caducado: pégalas otra vez.

**Error que menciona CloudFront y "account verification"**: algunas cuentas nuevas no pueden crear CloudFront. Usa el plan B, que publica la web directamente desde S3 (sin HTTPS, pero funciona):

```bash
USAR_CLOUDFRONT=no ./scripts/desplegar.sh
```

**Error "ROLLBACK_COMPLETE"**: un despliegue anterior falló a medias. Borra el stack y vuelve a desplegar:

```bash
sam delete --stack-name sea-web --region eu-west-1 --no-prompts
./scripts/desplegar.sh
```

**La web pone "API no disponible · datos de ejemplo"**: abre en el navegador la URL de la API que imprimió el script, añadiendo `/clubs` al final. Si ves `[]`, falta el paso 6. Si ves un error, pégalo en el chat de Cursor.

---

## Al acabar el hackathon: borrarlo todo

Así no gastas créditos:

```bash
BUCKET=$(aws cloudformation describe-stacks --stack-name sea-web --region eu-west-1 --query "Stacks[0].Outputs[?OutputKey=='WebBucketName'].OutputValue" --output text)
aws s3 rm "s3://$BUCKET" --recursive
sam delete --stack-name sea-web --region eu-west-1 --no-prompts
```

Coste mientras esté encendido: todo es de pago por uso (DynamoDB bajo demanda, Lambda, API Gateway HTTP, S3, CloudFront). Con el tráfico de una demo queda en céntimos, dentro de la capa gratuita.
