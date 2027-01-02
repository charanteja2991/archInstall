#include <arpa/inet.h>
#include <netdb.h>
#include <sys/socket.h>
#include <unistd.h>

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <string>
#include <thread>

bool has_network_connection(const char *host = "8.8.8.8", const char *port = "53")
{
    addrinfo hints{};
    hints.ai_family = AF_UNSPEC;
    hints.ai_socktype = SOCK_STREAM;

    addrinfo *res = nullptr;
    if (getaddrinfo(host, port, &hints, &res) != 0 || !res)
    {
        return false;
    }

    int sock = socket(res->ai_family, res->ai_socktype, res->ai_protocol);
    if (sock < 0)
    {
        freeaddrinfo(res);
        return false;
    }

    bool connected = (connect(sock, res->ai_addr, res->ai_addrlen) == 0);
    close(sock);
    freeaddrinfo(res);
    return connected;
}

int main(int argscount, char *args[])
{
    if (!has_network_connection())
    {
        if (std::string(args[1]) == "startup")
        {
            sleep(4);
            std::system("notify-send AutoGit 'No Network Connection, not downloading' -t 0");
        }
        else
        {
            std::system(
                "notify-send AutoGit 'No Network Connection, aborting, do this yourself' -t 0");
        }
        return 0;
    }

    std::cout << "Network Connection Detected\n";

    std::ifstream directories("directories.txt");

    if (std::string(args[1]) == "shutdown" || std::string(args[1]) == "reboot" ||
        std::string(args[1]) == "poweroff" || std::string(args[1]) == "restart")
    {
        bool should_shutdown = true;
        if (directories.is_open())
        {
            std::string directory;
            while (std::getline(directories, directory))
            {
                std::string msg = "notify-send AutoGit 'Uploading " + directory + "...'";
                std::system(msg.c_str());

                std::string cd = "cd " + directory;
                std::string cmd =
                    cd + "; git add .; git commit -m 'automated by AutoGit program'; git push;";
                if (std::system(cmd.c_str()) != 0)
                {
                    std::string errmsg =
                        std::string("notify-send Autogit '") + directory +
                        std::string(" -unable to upload, ABORTING REBOOT/SHUTDOWN' -t 0");
                    std::system(errmsg.c_str());

                    should_shutdown = false;
                    std::cerr << directory << "is not a git repository\n";
                }
            }
        }
        std::system("notify-send AutoGit Done ");
        sleep(1);

        if (should_shutdown)
        {
            if (std::string(args[1]) == "shutdown" || std::string(args[1]) == "poweroff")
            {
                std::thread shutdown_thread(std::system, "shutdown now");
                shutdown_thread.join();
            }
            else
            {
                std::thread reboot_thread(std::system, "reboot");
                reboot_thread.join();
            }
            /*std::string(args[1]) == "shutdown" || std::string(args[1]) == "poweroff"
                ? std::system("shutdown now")
                : std::system("reboot");*/
        }
    }
    else if (std::string(args[1]) == "startup" && directories.is_open())
    {
        std::string directory;
        while (std::getline(directories, directory))
        {
            std::string msg = "notify-send AutoGit 'Downloading " + directory + "...'";
            std::system(msg.c_str());

            std::string cd = "cd " + directory;
            std::string cmd = cd + "; git pull --rebase";
            std::system(cmd.c_str());
        }
        std::system("notify-send AutoGit Done ");
    }
}
