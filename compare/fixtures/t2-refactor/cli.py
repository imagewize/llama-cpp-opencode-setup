import sys
from users import get_user


def main(argv):
    u = get_user(int(argv[1]))
    print(u["name"] if u else "not found")


if __name__ == "__main__":
    main(sys.argv)
