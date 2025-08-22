/// <reference path="../pb_data/types.d.ts" />
migrate((app) => {
  const collection = app.findCollectionByNameOrId("pbc_3754236674")

  // update field
  collection.fields.addAt(6, new Field({
    "hidden": false,
    "id": "file742587758",
    "maxSelect": 1,
    "maxSize": 5000,
    "mimeTypes": [],
    "name": "avatarUrl",
    "presentable": false,
    "protected": false,
    "required": false,
    "system": false,
    "thumbs": [],
    "type": "file"
  }))

  return app.save(collection)
}, (app) => {
  const collection = app.findCollectionByNameOrId("pbc_3754236674")

  // update field
  collection.fields.addAt(6, new Field({
    "hidden": false,
    "id": "file742587758",
    "maxSelect": 1,
    "maxSize": 5,
    "mimeTypes": [],
    "name": "avatarUrl",
    "presentable": false,
    "protected": false,
    "required": false,
    "system": false,
    "thumbs": [],
    "type": "file"
  }))

  return app.save(collection)
})
