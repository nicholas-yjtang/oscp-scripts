import argparse
import os
# Import both standard (SSL) and unencrypted mailbox classes
from imap_tools import MailBox, MailBoxUnencrypted, errors

def main():
    parser = argparse.ArgumentParser(description="Stream inbox emails and download attachments.")
    parser.add_argument("-s", "--server", required=True, help="IMAP server address")
    parser.add_argument("-u", "--user", required=True, help="Your email username/address")
    parser.add_argument("-p", "--password", required=True, help="Your password")
    parser.add_argument("-l", "--limit", type=int, default=None, help="Limit the number of emails fetched")
    
    # Flags for SSL/Port customization
    parser.add_argument("--no-ssl", action="store_true", help="Disable SSL encryption (uses unencrypted IMAP)")
    parser.add_argument("--port", type=int, default=None, help="Force a custom port (Defaults: 993 for SSL, 143 for non-SSL)")
    
    # New flag for attachments destination
    parser.add_argument("-d", "--download-dir", default=None, help="Directory path to save email attachments (optional)")

    args = parser.parse_args()

    # Determine encryption strategy and assign default ports if none provided
    if args.no_ssl:
        mailbox_class = MailBoxUnencrypted
        chosen_port = args.port if args.port is not None else 143
        print(f"Connecting to {args.server} on port {chosen_port} (SSL DISABLED)...")
    else:
        mailbox_class = MailBox
        chosen_port = args.port if args.port is not None else 993
        print(f"Connecting securely to {args.server} on port {chosen_port} (SSL ENABLED)...")
    
    # Create the download directory if it doesn't exist
    if args.download_dir and not os.path.exists(args.download_dir):
        os.makedirs(args.download_dir)
    
    try:
        # Initialize the correct mailbox dynamically based on user flags
        with mailbox_class(args.server, port=chosen_port).login(args.user, args.password, initial_folder="INBOX") as mb:
            print("Fetching emails...\n")
            
            for msg in mb.fetch(limit=args.limit):
                print("=" * 60)
                print(f"From:    {msg.from_}")
                print(f"Date:    {msg.date}")
                print(f"Subject: {msg.subject}")
                print("-" * 60)
                print(msg.text.strip())
                
                # Check for and handle attachments
                if msg.attachments:
                    print("-" * 60)
                    print("Attachments found:")
                    for att in msg.attachments:
                        print(f" -> {att.filename} ({att.size} bytes)")
                        
                        # Save the file if a download directory was specified
                        if args.download_dir:
                            file_path = os.path.join(args.download_dir, att.filename)
                            with open(file_path, "wb") as f:
                                f.write(att.payload)
                            print(f"    Saved to: {file_path}")
                
                print("=" * 60 + "\n")
                
    except errors.MailboxLoginError:
        print("\nError: Login failed. Verify your username, password, or check if an App Password is required.")
    except Exception as e:
        print(f"\nAn error occurred: {e}")

if __name__ == "__main__":
    main()