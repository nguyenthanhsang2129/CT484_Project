/// <reference path="../pb_data/types.d.ts" />
migrate((app) => {
  const collection = app.findCollectionByNameOrId("pbc_232317621")

  // update field
  collection.fields.addAt(5, new Field({
    "hidden": false,
    "id": "file1804435106",
    "maxSelect": 1,
    "maxSize": 20000000,
    "mimeTypes": [],
    "name": "corverImage",
    "presentable": false,
    "protected": false,
    "required": false,
    "system": false,
    "thumbs": [],
    "type": "file"
  }))

  return app.save(collection)
}, (app) => {
  const collection = app.findCollectionByNameOrId("pbc_232317621")

  // update field
  collection.fields.addAt(5, new Field({
    "hidden": false,
    "id": "file1804435106",
    "maxSelect": 1,
    "maxSize": 15000,
    "mimeTypes": [],
    "name": "corverImage",
    "presentable": false,
    "protected": false,
    "required": false,
    "system": false,
    "thumbs": [],
    "type": "file"
  }))

  return app.save(collection)
})
