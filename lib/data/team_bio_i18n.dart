import '../models/models.dart';

/// Team translations of the showcase biographies. Catalan stays on [TeamStory].
/// The cangur writes the Catalan source once; these are the validated translations.
const _bios = <String, Map<String, BioCopy>>{
  'anna': {
    'es': BioCopy(
      rol: 'Maestra de educación infantil · 8 años en escuela infantil',
      qui:
          'Es maestra de educación infantil y primaria, con experiencia con niños de 4 meses a 12 años. Desde pequeña le ha gustado pasar tiempo con los más pequeños, y lleva 8 años trabajando en una escuela infantil. Es una persona implicada, flexible y muy afectuosa, que se adapta a las necesidades de cada niño y sabe detectar cuándo necesitan una actividad o un momento de relax y mimos.',
      trayectoria:
          'Tiene experiencia en escuela infantil y ha dado clases de inglés en una academia. También acumula 4-5 años como canguro en familias particulares, normalmente vinculadas al entorno escolar.',
      agrada:
          'Es una persona muy musical y la música es su hilo conductor. Disfruta especialmente de las actividades y manualidades de experimentación y sensoriales, y también de contar cuentos a los niños.',
      puntFort: 'La flexibilidad y el afecto. Conecta con los niños de forma rápida y natural, adaptándose siempre a cada situación.',
    ),
    'en': BioCopy(
      rol: 'Early years teacher · 8 years in nursery school',
      qui:
          'She is an early-years and primary teacher, with experience with children from 4 months to 12 years. She has loved spending time with little ones since she was small, and she has worked in a nursery for 8 years. She is committed, flexible and very affectionate, adapts to each child\'s needs, and notices when they need an activity or a quiet moment of cuddles.',
      trayectoria:
          'She has nursery-school experience and has taught English at an academy. She also has 4–5 years as a nanny for families, usually connected to the school setting.',
      agrada:
          'She is a very musical person and music runs through everything she does. She especially enjoys sensory and hands-on craft activities, and reading stories to the children.',
      puntFort: 'Flexibility and warmth. She connects with children quickly and naturally, and always adapts to the situation.',
    ),
    'fr': BioCopy(
      rol: 'Enseignante de maternelle · 8 ans en crèche',
      qui:
          'Elle est enseignante en maternelle et en primaire, avec de l\'expérience auprès d\'enfants de 4 mois à 12 ans. Depuis toute petite, elle aime passer du temps avec les plus jeunes, et elle travaille en crèche depuis 8 ans. Elle est impliquée, flexible et très affectueuse, s\'adapte aux besoins de chaque enfant et sait repérer quand il leur faut une activité ou un moment de calme et de câlins.',
      trayectoria:
          'Elle a de l\'expérience en crèche et a donné des cours d\'anglais dans une académie. Elle a aussi 4 à 5 ans comme nounou auprès de familles, le plus souvent liées au milieu scolaire.',
      agrada:
          'C\'est une personne très musicale et la musique est son fil conducteur. Elle aime particulièrement les activités et les bricolages d\'expérimentation et sensoriels, ainsi que raconter des histoires aux enfants.',
      puntFort: 'La flexibilité et l\'affection. Elle crée un lien avec les enfants vite et naturellement, en s\'adaptant toujours à chaque situation.',
    ),
  },
  'carla': {
    'es': BioCopy(
      rol: 'Bachillerato social · futura Educación Social',
      qui:
          'Acaba de terminar el bachillerato en la modalidad social y tiene previsto estudiar Educación Social. Siempre le ha gustado estar con los más pequeños y tiene mucha facilidad para que tanto ellos como ella disfruten del tiempo juntos. Su prioridad es que los niños se sientan en un espacio seguro y de confianza.',
      trayectoria:
          'El verano pasado trabajó en una guardería con niños y niñas de entre 3 y 7 años, acompañándolos en las excursiones, el día a día y las rutinas. Una experiencia que le confirmó su vocación de acompañar a los más pequeños.',
      agrada:
          'Las actividades en las que los niños tienen libertad para pensar, imaginar y crear. El dibujo, su afición preferida desde pequeña, es una de las actividades que más comparte con ellos.',
      puntFort: 'Saber poner límites cuando hace falta sin perder nunca la confianza ni el vínculo. Consigue que los niños se sientan cómodos y confiados.',
    ),
    'en': BioCopy(
      rol: 'Social-track baccalaureate · future social education',
      qui:
          'She has just finished the social-track baccalaureate and plans to study social education. She has always liked being with little children and finds it easy for everyone to enjoy the time together. Her priority is that the children feel safe and trusted.',
      trayectoria:
          'Last summer she worked in a nursery with children aged 3 to 7, joining them on outings and through the daily routines. It confirmed her wish to look after young children.',
      agrada:
          'Activities where children are free to think, imagine and create. Drawing, her favourite hobby since childhood, is one of the things she shares with them most.',
      puntFort: 'She can set limits when needed without losing trust or the bond. The children feel comfortable and confident with her.',
    ),
    'fr': BioCopy(
      rol: 'Baccalauréat filière sociale · future éducatrice',
      qui:
          'Elle vient de terminer un baccalauréat filière sociale et compte étudier l\'éducation spécialisée. Elle a toujours aimé être avec les plus petits et sait facilement faire en sorte que tout le monde profite du temps passé ensemble. Sa priorité est que les enfants se sentent dans un espace sûr et de confiance.',
      trayectoria:
          'L\'été dernier, elle a travaillé dans une structure d\'accueil avec des enfants de 3 à 7 ans, pour les sorties, le quotidien et les routines. Cette expérience a confirmé sa vocation d\'accompagner les plus petits.',
      agrada:
          'Les activités où les enfants sont libres de penser, d\'imaginer et de créer. Le dessin, son passe-temps préféré depuis toute petite, est l\'une des activités qu\'elle partage le plus avec eux.',
      puntFort: 'Elle sait poser des limites quand il le faut sans jamais perdre la confiance ni le lien. Elle fait en sorte que les enfants se sentent à l\'aise et en confiance.',
    ),
  },
  'julia': {
    'es': BioCopy(
      rol: 'Psicóloga y educadora · +4 años con niños en Andorra',
      qui:
          'Ha estudiado psicología y es educadora de vocación. Lleva más de cuatro años trabajando con niños en Andorra y es la persona que creó Mon Cangur para responder a una necesidad real: familias sin red de apoyo que necesitan a alguien de confianza. Conecta con los niños desde la calma y la cercanía, es tranquila y muy atenta.',
      trayectoria:
          'Ha trabajado más de 4 años como profesora de inglés para niños pequeños, tanto en academias como en guarderías de Andorra. Ha gestionado grupos de niños de 0 a 12 años en entornos educativos y de cuidado, con familias expatriadas y locales.',
      agrada:
          'Le gusta mucho cantar y poner música; cree que es una forma bonita de ayudar a retener lo aprendido y, a la vez, de desconectar y disfrutar con los niños. Le apasionan las manualidades y le encantan los juegos lúdicos.',
      puntFort:
          'Su proactividad y su capacidad de adaptación. Su creatividad y la conexión con los niños le permiten crear un entorno de confianza tanto para los más pequeños como para sus familias.',
    ),
    'en': BioCopy(
      rol: 'Psychologist and educator · 4+ years with children in Andorra',
      qui:
          'She studied psychology and is an educator by vocation. She has worked with children in Andorra for more than four years and created Mon Cangur for a real need: families without a support network who need someone they can trust. She connects with children calmly and closely, and she is quiet and very attentive.',
      trayectoria:
          'She has taught English to young children for more than 4 years, in academies and nurseries in Andorra. She has looked after groups from 0 to 12 in education and care settings, with both expat and local families.',
      agrada:
          'She loves singing and playing music. She sees it as a lovely way to help children remember what they learn, and also to switch off and enjoy time together. She is passionate about crafts and playful games.',
      puntFort:
          'Her initiative and her ability to adapt. Her creativity and her connection with children let her build a trusting setting for the little ones and for their families.',
    ),
    'fr': BioCopy(
      rol: 'Psychologue et éducatrice · plus de 4 ans avec des enfants en Andorre',
      qui:
          'Elle a étudié la psychologie et elle est éducatrice par vocation. Elle travaille avec des enfants en Andorre depuis plus de quatre ans et elle a créé Mon Cangur pour répondre à un vrai besoin : des familles sans réseau de soutien qui ont besoin de quelqu\'un de confiance. Elle crée un lien avec les enfants dans le calme et la proximité ; elle est posée et très attentive.',
      trayectoria:
          'Elle a travaillé plus de 4 ans comme professeure d\'anglais pour de jeunes enfants, dans des académies et des crèches en Andorre. Elle a accompagné des groupes d\'enfants de 0 à 12 ans dans des cadres éducatifs et de garde, avec des familles expatriées et locales.',
      agrada:
          'Elle aime beaucoup chanter et mettre de la musique. Pour elle, c\'est une belle façon d\'aider à retenir ce qu\'on apprend et, en même temps, de déconnecter et de profiter avec les enfants. Elle est passionnée de bricolage et elle adore les jeux.',
      puntFort:
          'Sa proactivité et sa capacité d\'adaptation. Sa créativité et le lien avec les enfants lui permettent de créer un climat de confiance pour les plus petits comme pour leurs familles.',
    ),
  },
  'noha': {
    'es': BioCopy(
      rol: 'Educadora infantil · 2 años en escuela infantil',
      qui:
          'Es educadora infantil por pasión, una profesión que ejerce con ilusión cada día. Le encantan los niños y disfruta acompañándolos en su crecimiento, respetando sus ritmos y sus emociones. Es una persona cercana, empática y creativa, que sabe combinar el juego, el aprendizaje y el afecto en cada momento.',
      trayectoria:
          'Ha trabajado durante dos años en escuelas infantiles, donde puso en práctica todo lo que aprendió durante su formación. También ha trabajado como canguro acompañando a los niños con los deberes y reforzando idiomas.',
      agrada:
          'Le encanta proponer actividades variadas: desde la experimentación sensorial y las manualidades hasta la psicomotricidad. Disfruta especialmente del yoga infantil, que combina con cuentos y música, y también de organizar salidas al aire libre.',
      puntFort:
          'La versatilidad y la empatía. Sabe leer las necesidades de cada niño y ofrecerle lo que más le conviene en cada momento, conectando con ellos de forma rápida y auténtica.',
    ),
    'en': BioCopy(
      rol: 'Early-years educator · 2 years in nursery school',
      qui:
          'She is an early-years educator by passion, and she does the work with joy every day. She loves children and likes walking alongside them as they grow, respecting their pace and their feelings. She is warm, empathic and creative, and she mixes play, learning and affection in every moment.',
      trayectoria:
          'She spent two years in nursery schools, putting into practice what she learned in her training. She has also worked as a nanny, helping with homework and reinforcing languages.',
      agrada:
          'She loves offering varied activities, from sensory play and crafts to movement. She especially enjoys children\'s yoga, mixed with stories and music, and organising time outdoors.',
      puntFort: 'Versatility and empathy. She reads what each child needs and offers what suits them in the moment, connecting quickly and genuinely.',
    ),
    'fr': BioCopy(
      rol: 'Éducatrice de jeunes enfants · 2 ans en crèche',
      qui:
          'Elle est éducatrice de jeunes enfants par passion, un métier qu\'elle exerce avec enthousiasme chaque jour. Elle adore les enfants et aime les accompagner dans leur croissance, en respectant leurs rythmes et leurs émotions. Elle est proche, empathique et créative, et elle sait mêler le jeu, l\'apprentissage et l\'affection à chaque moment.',
      trayectoria:
          'Elle a travaillé deux ans en crèche, où elle a mis en pratique tout ce qu\'elle avait appris pendant sa formation. Elle a aussi été nounou, pour accompagner les devoirs et renforcer les langues.',
      agrada:
          'Elle adore proposer des activités variées : de l\'expérimentation sensorielle et du bricolage à la psychomotricité. Elle aime particulièrement le yoga pour enfants, qu\'elle associe aux histoires et à la musique, et aussi organiser des sorties en plein air.',
      puntFort:
          'La polyvalence et l\'empathie. Elle sait lire les besoins de chaque enfant et lui proposer ce qui lui convient le mieux à chaque moment, en créant un lien rapide et sincère.',
    ),
  },
  'paula': {
    'es': BioCopy(
      rol: 'Fisioterapeuta y profesora de yoga · +15 años con niños',
      qui:
          'Es fisioterapeuta y profesora de yoga y Pilates, con una larga trayectoria acompañando a niños. Le gusta mucho estar con ellos porque disfruta jugando y ayudándoles a descubrir y desarrollar sus habilidades. Es responsable, afectuosa, dinámica y paciente, y sabe crear un ambiente de confianza y seguridad.',
      trayectoria:
          'Lleva más de 15 años trabajando con niños, sobre todo como instructora de esquí en clubes y escuelas de esquí, acompañando a niños de distintas edades. También tiene formación y experiencia como fisioterapeuta y profesora de yoga y Pilates.',
      agrada:
          'Las actividades al aire libre, el juego de movimiento y la psicomotricidad, así como dibujar, hacer manualidades y escuchar música. Adapta siempre las propuestas a la edad y a los intereses de cada niño.',
      puntFort:
          'La capacidad de adaptarse a cada niño y crear un vínculo de confianza. Su formación como fisioterapeuta y profesora de yoga le aporta herramientas valiosas para entender y acompañar el desarrollo y el bienestar de los niños.',
    ),
    'en': BioCopy(
      rol: 'Physiotherapist and yoga teacher · 15+ years with children',
      qui:
          'She is a physiotherapist and a yoga and Pilates teacher, with a long record of looking after children. She likes being with them because she enjoys playing and helping them discover and build their skills. She is responsible, warm, energetic and patient, and she knows how to create a safe, trusting atmosphere.',
      trayectoria:
          'She has worked with children for more than 15 years, mainly as a ski instructor in clubs and ski schools, with children of different ages. She is also trained and experienced as a physiotherapist and as a yoga and Pilates teacher.',
      agrada:
          'Outdoor activities, movement play and motor skills, as well as drawing, crafts and music. She always adapts what she offers to each child\'s age and interests.',
      puntFort:
          'She adapts to each child and builds a bond of trust. Her training as a physiotherapist and yoga teacher gives her useful tools to understand and support children\'s development and wellbeing.',
    ),
    'fr': BioCopy(
      rol: 'Kinésithérapeute et professeure de yoga · plus de 15 ans avec des enfants',
      qui:
          'Elle est kinésithérapeute et professeure de yoga et de Pilates, avec un long parcours auprès des enfants. Elle aime beaucoup être avec eux parce qu\'elle prend plaisir à jouer et à les aider à découvrir et à développer leurs capacités. Elle est responsable, affectueuse, dynamique et patiente, et elle sait créer un climat de confiance et de sécurité.',
      trayectoria:
          'Elle travaille avec des enfants depuis plus de 15 ans, surtout comme monitrice de ski dans des clubs et des écoles de ski, avec des enfants d\'âges différents. Elle a aussi une formation et de l\'expérience comme kinésithérapeute et professeure de yoga et de Pilates.',
      agrada:
          'Les activités en plein air, le jeu moteur et la psychomotricité, ainsi que le dessin, le bricolage et la musique. Elle adapte toujours les propositions à l\'âge et aux intérêts de chaque enfant.',
      puntFort:
          'Sa capacité à s\'adapter à chaque enfant et à créer un lien de confiance. Sa formation de kinésithérapeute et de professeure de yoga lui donne des outils précieux pour comprendre et accompagner le développement et le bien-être des enfants.',
    ),
  },
};

BioCopy? teamBio(String slug, String code) => _bios[slug]?[code];
