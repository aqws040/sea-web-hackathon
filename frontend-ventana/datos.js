// Datos de ejemplo. Sustitúyelos por los clubs y eventos reales de SEA.
// scripts/cargar-datos.sh sube este mismo archivo a DynamoDB.
// Fechas en formato AAAA-MM-DD o AAAA-MM-DDTHH:MM. Los eventos pasados no se muestran.
window.SEA_DATOS_EJEMPLO = {
  clubs: [
    {
      id: "uc3m",
      nombre: "Club de Emprendimiento UC3M",
      universidad: "Universidad Carlos III de Madrid",
      descripcion: "Talleres de validación de ideas y un demo day al final de cada cuatrimestre.",
      enlace: "https://www.uc3m.es"
    },
    {
      id: "upm",
      nombre: "Club de Emprendimiento UPM",
      universidad: "Universidad Politécnica de Madrid",
      descripcion: "Equipos técnicos que prototipan hardware y software en sprints de seis semanas.",
      enlace: "https://www.upm.es"
    },
    {
      id: "ucm",
      nombre: "Club de Emprendimiento UCM",
      universidad: "Universidad Complutense de Madrid",
      descripcion: "Mezcla perfiles de negocio, humanidades y ciencias para lanzar proyectos con impacto social.",
      enlace: "https://www.ucm.es"
    },
    {
      id: "uam",
      nombre: "Club de Emprendimiento UAM",
      universidad: "Universidad Autónoma de Madrid",
      descripcion: "Mentorías con antiguos alumnos fundadores y retos con empresas del campus.",
      enlace: "https://www.uam.es"
    },
    {
      id: "urjc",
      nombre: "Club de Emprendimiento URJC",
      universidad: "Universidad Rey Juan Carlos",
      descripcion: "Comunidad repartida entre campus, con encuentros mensuales para presentar avances.",
      enlace: "https://www.urjc.es"
    },
    {
      id: "comillas",
      nombre: "Club de Emprendimiento Comillas",
      universidad: "Universidad Pontificia Comillas",
      descripcion: "Foco en modelos de negocio y en preparar la primera ronda de financiación.",
      enlace: "https://www.comillas.edu"
    }
  ],
  eventos: [
    {
      id: "2026-12-pitch",
      nombre: "Noche de pitches de invierno",
      club: "Club de Emprendimiento UC3M",
      fecha: "2026-12-15T18:30",
      lugar: "Campus de Getafe",
      descripcion: "Diez equipos, tres minutos cada uno.",
      enlace: ""
    },
    {
      id: "2027-01-hack",
      nombre: "Hackathon de producto",
      club: "Club de Emprendimiento UPM",
      fecha: "2027-01-23T10:00",
      lugar: "Campus de Montegancedo",
      descripcion: "Un día para pasar de idea a prototipo.",
      enlace: ""
    },
    {
      id: "2027-02-fundadores",
      nombre: "Charla con fundadores",
      club: "Club de Emprendimiento UAM",
      fecha: "2027-02-10T17:00",
      lugar: "Campus de Cantoblanco",
      descripcion: "Antiguos alumnos cuentan qué harían distinto.",
      enlace: ""
    },
    {
      id: "2027-03-sea",
      nombre: "Encuentro de todos los clubs SEA",
      club: "SEA",
      fecha: "2027-03-06T11:00",
      lugar: "Madrid",
      descripcion: "La reunión anual de toda la red.",
      enlace: ""
    }
  ]
};
