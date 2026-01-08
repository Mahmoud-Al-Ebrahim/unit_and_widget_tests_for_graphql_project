// get categories fake response

final Map<String, dynamic> getCategoriesInvalidResponse = {
  "categories": [
    {
      "id": "1",
      "title": "Work",
      "user_id": "123",
      "created_at": "2025-01-01T00:00:00Z",
    },
    {
      "id": "2",
      "title": "Personal",
      "user_id": "456",
      "created_at": "2025-01-02T00:00:00Z",
    },
  ],
};

final Map<String, dynamic> getCategoriesFakeResponse = {
  "category": [
    {
      "id": "1",
      "title": "Work",
      "user_id": "123",
      "created_at": "2025-01-01T00:00:00Z",
    },
    {
      "id": "2",
      "title": "Personal",
      "user_id": "456",
      "created_at": "2025-01-02T00:00:00Z",
    },
  ],
};

final addCategoryInvalidResponse = {
  'insert_categories': {
    // wrong key
    'returning': [], // Empty array - no category was inserted
  },
};

final Map<String, dynamic> addCategorySuccessResponse = {
  'insert_category': {
    'returning': [
      {
        'id': 'new-category-123',
        'title': 'Test Category',
        'created_at': '2023-10-01T10:30:00.000Z',
        'user_id': 'user123',
      },
    ],
  },
};

final Map<String, dynamic> deleteCategoryResponse = {
  'delete_category': {
    'returning': [
      {'id': '1'},
    ],
  },
};

final Map<String, dynamic> deleteNoteResponse = {
  'delete_note': {
    'returning': [
      {'id': '1'},
    ],
  },
};


final Map<String , dynamic> editCategoryResponse  = {
  'update_category': {
    'returning': [
      {'id': '1'}
    ]
  }
};


// notes

final getUnspecifiedNotesResponse = {
  'note': [
    {
      'id': 'note-1',
      'title': 'Note without category 1',
      'user_id': 'user123',
      'description': 'Description 1',
      'created_at': '2023-10-01T10:30:00.000Z',
      'category_id': null, // Important: null category_id
    },
    {
      'id': 'note-2',
      'title': 'Note without category 2',
      'user_id': 'user123',
      'description': 'Description 2',
      'created_at': '2023-10-01T11:30:00.000Z',
      'category_id': null, // Important: null category_id
    }
  ]
};

final Map<String , dynamic> getAnotherPageOfUnspecifiedNotes = {
  'note': [
    {
      'id': 'note-1',
      'title': 'Note without category',
      'user_id': 'user123',
      'description': 'Description',
      'created_at': '2023-10-01T10:30:00.000Z',
      'category_id': null,
    }
  ]
};


final Map<String , dynamic> invalidResponseOfGetUnspecifiedNotes = {
  'notes': [  // Wrong key - should be 'note'
    {
      'id': 'note-1',
      'title': 'Note 1',
    }
  ]
};


final addNoteResponse = {
  'insert_note': {
    'returning': [
      {
        'id': 'new-note-123',
        'title': 'Test Note',
        'description': 'Test Description',
        'category_id': 'category-123',
        'created_at': '2023-10-01T10:30:00.000Z',
        'user_id': 'user123',
      }
    ]
  }
};

final addNoteResponseWithoutCategoryId = {
  'insert_note': {
    'returning': [
      {
        'id': 'new-note-123',
        'title': 'Test Note',
        'description': 'Test Description',
        'category_id': null,
        'created_at': '2023-10-01T10:30:00.000Z',
        'user_id': 'user123',
      }
    ]
  }
};

final addNoteInvalidResponse = {
  'insert_notess': { // wrong key
    'returning': [
      {
        'id': 'new-note-123',
        'title': 'Test Note',
        'description': 'Test Description',
        'category_id': 'category-123',
        'created_at': '2023-10-01T10:30:00.000Z',
        'user_id': 'user123',
      }
    ]
  }
};