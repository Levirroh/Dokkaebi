package main

import (
	"fmt"
	"io"
	"net"
	"net/http"
	"net/url"
	"os"
	"strings"
	"time"
)

var websiteUrl = "https://www.pinguinapp.com.br/"
var userAgent = "Levirroh/1.0 (+https://github.com/levirroh)"
var websiteInfo = WebsiteInfo{}

type WebsiteInfo struct {
	URL           string
	Status        string
	StatusCode    int
	Protocol      string
	ContentType   string
	ContentLength int64
	Header        HeaderInfo
	Cookies       []*http.Cookie
	Redirects     []string
	ResponseTime  time.Duration
	IPv4s         []net.IP
	IPv6s         []net.IP
	PTR           []string
	MXRecords     []*net.MX
	NSRecords     []*net.NS
	TXTRecords    []string
	CNAME         string
	TLS           TLSInfo
}

type HeaderInfo struct {
	Server string
	Values http.Header
}

type TLSInfo struct {
	Version             uint16
	CipherSuite         uint16
	CertificateIssuer   string
	CertificateValidity string
}

func main() {

	getWebsiteInfo()

	var website = parseUrl(websiteUrl)

	getDnsInfo(website)

	website = strings.TrimPrefix(website, "www.")

	getNetworkInfo(website)

	printWebsiteInfo()
}

func parseUrl(string) (website string) {
	parsedUrl, err := url.Parse(websiteUrl)

	if err != nil {
		fmt.Println(err)
		return
	}

	return parsedUrl.Hostname()
}

func getWebsiteInfo() {

	var redirects []string

	client := &http.Client{
		CheckRedirect: func(req *http.Request, via []*http.Request) error {
			redirects = append(redirects, req.URL.String())

			if len(via) >= 100 {
				return http.ErrUseLastResponse
			}
			return nil
		},
	}

	time.Now()
	resp, err := client.Get(websiteUrl)

	start := time.Now()
	if err != nil {
		fmt.Println("Erro: ", err)
		return
	}

	// defer: adia a ação para ocorrer quando a função atual terminar (neste caso a main)
	defer resp.Body.Close()

	_, err = io.Copy(io.Discard, resp.Body)

	if err != nil {
		fmt.Println("Erro: ", err)
		return
	}

	elapsed := time.Since(start)

	websiteInfo.URL = websiteUrl
	websiteInfo.Status = resp.Status
	websiteInfo.StatusCode = resp.StatusCode
	websiteInfo.Protocol = resp.Proto
	websiteInfo.ContentType = resp.Header.Get("Content-Type")
	websiteInfo.ContentLength = resp.ContentLength
	websiteInfo.ResponseTime = elapsed
	websiteInfo.Redirects = redirects
	websiteInfo.Cookies = resp.Cookies()

	// HEADER

	websiteInfo.Header.Server = resp.Header.Get("Server")
	websiteInfo.Header.Values = resp.Header

	//TLS

	websiteInfo.TLS.Version = resp.TLS.Version
	websiteInfo.TLS.CipherSuite = resp.TLS.CipherSuite
}

func getDnsInfo(website string) {
	ips, err := net.LookupIP(website)
	if err != nil {
		fmt.Fprintf(os.Stderr, "Erro ao buscar IP: %v\n", err)
		return
	}

	for _, ip := range ips {
		if strings.Contains(".", ip.To4().String()) {
			websiteInfo.IPv4s = append(websiteInfo.IPv4s, ip)
		} else {
			websiteInfo.IPv4s = append(websiteInfo.IPv6s, ip)

		}

		names, err := net.LookupAddr(ip.String())
		if err != nil {
			websiteInfo.PTR = append(websiteInfo.PTR, "Erro ao buscar ip %s \n", err.Error())
			continue
		}

		for _, name := range names {
			websiteInfo.PTR = append(websiteInfo.PTR, name)
		}
	}
}

func getNetworkInfo(website string) {

	mxRecords, err := net.LookupMX(website)
	if err != nil {
		fmt.Println("Erro: ", err)
	}

	for _, mx := range mxRecords {
		websiteInfo.MXRecords = append(websiteInfo.MXRecords, mx)
	}

	nsRecords, err := net.LookupNS(website)
	if err != nil {
		fmt.Println("Erro: ", err)
	}

	for _, ns := range nsRecords {
		websiteInfo.NSRecords = append(websiteInfo.NSRecords, ns)
	}

	txtRecords, err := net.LookupTXT(website)
	if err != nil {
		fmt.Println("Erro: ", err)
	}

	for _, txt := range txtRecords {
		websiteInfo.TXTRecords = append(websiteInfo.TXTRecords, txt)
	}

	var cname, errCname = net.LookupCNAME(website)

	if errCname != nil {
		fmt.Println("Erro: ", errCname)
	}

	websiteInfo.CNAME = cname

}

func printWebsiteInfo() {
	fmt.Printf("URL: %s \n", websiteInfo.URL)
	fmt.Printf("Status: %s \n", websiteInfo.Status)
	fmt.Printf("Status CODE: %v", websiteInfo.StatusCode)
	fmt.Printf("Protocol: %s \n", websiteInfo.Protocol)
	fmt.Printf("Content-Type: %s \n", websiteInfo.ContentType)
	fmt.Printf("Content-Length: %v \n", websiteInfo.ContentLength)
	fmt.Printf("------- \n")
	fmt.Printf("Header Info: \n")
	fmt.Printf("Server: %s \n", websiteInfo.Header.Server)
	fmt.Printf("------- \n")

	fmt.Printf("Cookies: \n")
	for i, cookie := range websiteInfo.Cookies {
		fmt.Printf("%v: %s \n", i, cookie)
	}
	fmt.Printf("------- \n")
	fmt.Printf("Redirects: \n")

	for i, redirect := range websiteInfo.Redirects {
		fmt.Printf("%v: %s \n", i, redirect)
	}

	fmt.Printf("Response Time: %v \n", websiteInfo.ResponseTime)
	fmt.Printf("------- \n")
	fmt.Printf("IPV4's:")

	for i, ip := range websiteInfo.IPv4s {
		fmt.Printf("%v: %s \n", i, ip)
	}

	fmt.Printf("------- \n")

	fmt.Printf("IPV6's: \n")

	for i, ip := range websiteInfo.IPv6s {
		fmt.Printf("%v: %s \n", i, ip)
	}

	fmt.Printf("------- \n")

	fmt.Printf("PTR: \n")

	for i, ptr := range websiteInfo.PTR {
		fmt.Printf("%v: %s \n", i, ptr)
	}

	fmt.Printf("------- \n")

	fmt.Printf("MXRecords: \n")

	for i, mx := range websiteInfo.MXRecords {
		fmt.Printf("%v: %v \n", i, mx)
	}

	fmt.Printf("------- \n")

	fmt.Printf("NSRecords: \n")

	for i, ns := range websiteInfo.NSRecords {
		fmt.Printf("%v: %v \n", i, ns)
	}

	fmt.Printf("------- \n")

	fmt.Printf("TXTRecords \n")

	for i, txt := range websiteInfo.TXTRecords {
		fmt.Printf("%v: %v \n", i, txt)
	}

	fmt.Printf("------- \n")

	fmt.Printf("CNAME: %s \n", websiteInfo.CNAME)

	fmt.Printf("------- \n")

	fmt.Printf("TLS Info: %s \n", websiteInfo.CNAME)
	fmt.Printf("Version: %s \n", websiteInfo.TLS.Version)
	fmt.Printf("Cipher Suite: %s \n", websiteInfo.TLS.CipherSuite)
	fmt.Printf("Certificate Issuer: %s \n", websiteInfo.TLS.CertificateIssuer)
	fmt.Printf("Certificate Validity: %s \n", websiteInfo.TLS.CertificateValidity)
}
