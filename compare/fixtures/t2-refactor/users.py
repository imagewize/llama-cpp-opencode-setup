USERS = {1: {"name": "Ada", "deleted": False}, 2: {"name": "Bob", "deleted": True}}


def get_user(id):
    """Return the user dict or None."""
    return USERS.get(id)
