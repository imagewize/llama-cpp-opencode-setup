from users import get_user


def user_name(id):
    u = get_user(id)
    return u["name"] if u else "unknown"
