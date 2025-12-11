class Person {
  final String name;
  final String phone;
  final String picture;
  const Person(this.name, this.phone, this.picture);
}

final List<Person> people = _people
    .map((e) => Person(
        e['name'] as String, e['phone'] as String, e['picture'] as String)).toList(growable: false);

final List<Map<String, Object>> _people = [
  {
    "_id": "66fc1a44affc7fe80cb0ef9b",
    "index": 0,
    "guid": "42462264-a091-4fb5-96f1-54cca1f9a616",
    "isActive": true,
    "balance": "2,199.47",
    "picture": "http://placehold.it/32x32",
    "age": 36,
    "eyeColor": "brown",
    "name": "Estela Knox",
    "gender": "female",
    "company": "SHEPARD",
    "email": "estelaknox@shepard.com",
    "phone": "+1 (915) 492-2155",
    "address": "301 Crown Street, Yukon, Arizona, 8593",
    "about": "Aliquip labore cillum magna aute proident esse aliquip aute ad fugiat dolore elit eu. Lorem qui enim adipisicing elit est mollit consectetur aliqua. Veniam eu nostrud voluptate voluptate quis nulla ex. Lorem ipsum ullamco culpa occaecat elit adipisicing in laborum velit commodo excepteur veniam et.\r\n",
    "registered": "2014-10-24T04:12:17 -07:00",
    "latitude": 69.93018,
    "longitude": -109.210464,
    "tags": [
      "excepteur",
      "sunt",
      "elit",
      "officia",
      "adipisicing",
      "irure",
      "reprehenderit"
    ],
    "friends": [
      {
        "id": 0,
        "name": "Carmela Reynolds"
      },
      {
        "id": 1,
        "name": "Rasmussen Oliver"
      },
      {
        "id": 2,
        "name": "Nikki Mooney"
      }
    ],
    "greeting": "Hello, Estela Knox! You have 3 unread messages.",
    "favoriteFruit": "apple"
  },
  {
    "_id": "66fc1a4436c437205baa8b82",
    "index": 1,
    "guid": "ca062ea5-09fe-49b3-84be-0f7b256e0e96",
    "isActive": false,
    "balance": "1,258.12",
    "picture": "http://placehold.it/32x32",
    "age": 24,
    "eyeColor": "green",
    "name": "Bethany Mclaughlin",
    "gender": "female",
    "company": "FANGOLD",
    "email": "bethanymclaughlin@fangold.com",
    "phone": "+1 (880) 457-3854",
    "address": "611 Myrtle Avenue, Stewart, Iowa, 1378",
    "about": "Sint officia velit labore voluptate id ex nisi id ipsum enim consectetur proident deserunt. Minim nulla culpa adipisicing et est. Nisi et eiusmod anim et aute nostrud deserunt veniam ut ullamco id incididunt quis aliquip. Aliqua ea amet ea ut elit et. Excepteur incididunt do aliqua non laborum elit laborum ut duis minim eu deserunt.\r\n",
    "registered": "2017-08-10T05:28:44 -07:00",
    "latitude": -6.077627,
    "longitude": -172.364754,
    "tags": [
      "laborum",
      "magna",
      "veniam",
      "qui",
      "elit",
      "nulla",
      "anim"
    ],
    "friends": [
      {
        "id": 0,
        "name": "Cline Bernard"
      },
      {
        "id": 1,
        "name": "Frazier Moss"
      },
      {
        "id": 2,
        "name": "Gillespie Madden"
      }
    ],
    "greeting": "Hello, Bethany Mclaughlin! You have 5 unread messages.",
    "favoriteFruit": "banana"
  },
  {
    "_id": "66fc1a44a169f4a0317b0ceb",
    "index": 2,
    "guid": "39535590-5d10-4331-920c-19b761a53490",
    "isActive": true,
    "balance": "1,236.18",
    "picture": "http://placehold.it/32x32",
    "age": 29,
    "eyeColor": "brown",
    "name": "Nancy Hopkins",
    "gender": "female",
    "company": "HELIXO",
    "email": "nancyhopkins@helixo.com",
    "phone": "+1 (983) 595-3484",
    "address": "981 Murdock Court, Williamson, Guam, 6491",
    "about": "Eu sit exercitation qui voluptate esse tempor anim adipisicing veniam. Incididunt incididunt aute voluptate minim labore labore consectetur labore nulla. Excepteur pariatur proident id nisi. Culpa et laborum mollit et laboris id amet et id aliqua do. In dolore nostrud enim quis ut voluptate non id enim enim. Eiusmod do tempor ad sint velit qui magna fugiat proident ad. Quis quis deserunt esse enim veniam tempor incididunt ipsum.\r\n",
    "registered": "2019-04-22T02:05:32 -07:00",
    "latitude": 46.760328,
    "longitude": 42.333847,
    "tags": [
      "laboris",
      "mollit",
      "commodo",
      "commodo",
      "veniam",
      "pariatur",
      "aliqua"
    ],
    "friends": [
      {
        "id": 0,
        "name": "Arnold Craft"
      },
      {
        "id": 1,
        "name": "Whitaker Shelton"
      },
      {
        "id": 2,
        "name": "Roxanne Waller"
      }
    ],
    "greeting": "Hello, Nancy Hopkins! You have 6 unread messages.",
    "favoriteFruit": "strawberry"
  },
  {
    "_id": "66fc1a4464af5a445c5721cb",
    "index": 3,
    "guid": "48541866-b76b-4993-bc10-5a5833a08c39",
    "isActive": false,
    "balance": "3,151.74",
    "picture": "http://placehold.it/32x32",
    "age": 34,
    "eyeColor": "brown",
    "name": "Millie Daniels",
    "gender": "female",
    "company": "OPTICON",
    "email": "milliedaniels@opticon.com",
    "phone": "+1 (964) 497-2587",
    "address": "670 Pulaski Street, Bennett, North Carolina, 4410",
    "about": "Lorem mollit sunt excepteur proident irure do cupidatat mollit nisi ad Lorem. Anim anim in sint occaecat ullamco. Aliqua enim magna quis minim do. Velit nulla labore laboris irure exercitation id Lorem labore mollit sit consequat pariatur. Voluptate velit minim veniam in.\r\n",
    "registered": "2016-05-18T12:57:17 -07:00",
    "latitude": -54.203743,
    "longitude": 112.163534,
    "tags": [
      "ipsum",
      "ea",
      "nisi",
      "cillum",
      "cillum",
      "in",
      "nisi"
    ],
    "friends": [
      {
        "id": 0,
        "name": "Porter Vincent"
      },
      {
        "id": 1,
        "name": "Emily Burns"
      },
      {
        "id": 2,
        "name": "Carly Goodwin"
      }
    ],
    "greeting": "Hello, Millie Daniels! You have 8 unread messages.",
    "favoriteFruit": "strawberry"
  },
  {
    "_id": "66fc1a44d454a4aa7ef5352c",
    "index": 4,
    "guid": "dbcd3416-8fa5-4be8-a020-3f134cb9479f",
    "isActive": true,
    "balance": "3,279.44",
    "picture": "http://placehold.it/32x32",
    "age": 23,
    "eyeColor": "green",
    "name": "Shelton Nunez",
    "gender": "male",
    "company": "PANZENT",
    "email": "sheltonnunez@panzent.com",
    "phone": "+1 (939) 558-2821",
    "address": "330 Linden Street, Villarreal, New Mexico, 9344",
    "about": "Mollit esse ut elit do pariatur aliquip minim cupidatat nisi. Cupidatat incididunt id consectetur minim proident adipisicing incididunt ullamco incididunt ea dolore cillum in eu. Qui dolore do cillum sint officia minim sint commodo voluptate veniam fugiat sit.\r\n",
    "registered": "2020-10-11T07:19:47 -07:00",
    "latitude": -16.857831,
    "longitude": -1.28331,
    "tags": [
      "mollit",
      "id",
      "nisi",
      "duis",
      "sit",
      "quis",
      "proident"
    ],
    "friends": [
      {
        "id": 0,
        "name": "Rhonda Herrera"
      },
      {
        "id": 1,
        "name": "Pierce Schroeder"
      },
      {
        "id": 2,
        "name": "Tracey Calhoun"
      }
    ],
    "greeting": "Hello, Shelton Nunez! You have 4 unread messages.",
    "favoriteFruit": "apple"
  }
];