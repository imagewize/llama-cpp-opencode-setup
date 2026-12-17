from users import get_user


def report(ids):
    return [f"{i}: {get_user(i)['name']}" for i in ids if get_user(i)]
