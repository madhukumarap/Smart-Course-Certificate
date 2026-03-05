// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract CertificateContract {
    struct Certificate {
        string studentName;
        string courseName;
        string issueDate;
        string certificateHash;
        bool isValid;
        address issuer;
    }
    
    mapping(string => Certificate) public certificates;
    mapping(address => bool) public authorizedIssuers;
    
    event CertificateIssued(string certificateHash, string studentName, address issuer);
    event CertificateRevoked(string certificateHash);
    event VerificationLog(string certificateHash, address verifier, bool isValid);
    
    modifier onlyAuthorized() {
        require(authorizedIssuers[msg.sender], "Not authorized to issue certificates");
        _;
    }
    
    constructor() {
        authorizedIssuers[msg.sender] = true;
    }
    
    function addAuthorizedIssuer(address _issuer) public onlyAuthorized {
        authorizedIssuers[_issuer] = true;
    }
    
    function issueCertificate(
        string memory _studentName,
        string memory _courseName,
        string memory _issueDate,
        string memory _certificateHash
    ) public onlyAuthorized {
        require(certificates[_certificateHash].issuer == address(0), "Certificate already exists");
        
        certificates[_certificateHash] = Certificate({
            studentName: _studentName,
            courseName: _courseName,
            issueDate: _issueDate,
            certificateHash: _certificateHash,
            isValid: true,
            issuer: msg.sender
        });
        
        emit CertificateIssued(_certificateHash, _studentName, msg.sender);
    }
    
    function revokeCertificate(string memory _certificateHash) public onlyAuthorized {
        require(certificates[_certificateHash].issuer != address(0), "Certificate does not exist");
        require(certificates[_certificateHash].issuer == msg.sender, "Only issuer can revoke");
        
        certificates[_certificateHash].isValid = false;
        emit CertificateRevoked(_certificateHash);
    }
    
    function verifyCertificate(string memory _certificateHash) public returns (bool, string memory, string memory, string memory) {
        Certificate memory cert = certificates[_certificateHash];
        
        if (cert.issuer == address(0)) {
            emit VerificationLog(_certificateHash, msg.sender, false);
            return (false, "", "", "");
        }
        
        emit VerificationLog(_certificateHash, msg.sender, cert.isValid);
        return (cert.isValid, cert.studentName, cert.courseName, cert.issueDate);
    }
    
    function getCertificateDetails(string memory _certificateHash) public view returns (
        string memory studentName,
        string memory courseName,
        string memory issueDate,
        bool isValid
    ) {
        Certificate memory cert = certificates[_certificateHash];
        return (cert.studentName, cert.courseName, cert.issueDate, cert.isValid);
    }
}